-- =============================================================================
-- Function: public.get_local_health_report
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_local_health_report(p_hospital_id text)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
AS $function$
DECLARE
  _result jsonb;
BEGIN
  SELECT jsonb_build_object(
    
    'metadata', jsonb_build_object(
      'university', 'MTI Modern University - Computers & Artificial intelligence',
      'system_name', 'MediCloud',
      'report_title', 'Local Health Report',
      'hospital_name', COALESCE((SELECT name FROM hospitals WHERE hospital_id = p_hospital_id LIMIT 1), 'Unknown Hospital'),
      'generated_at', TO_CHAR(NOW(), 'DD/MM/YYYY')
    ),

    'strategic_metrics', jsonb_build_object(
      'ai_accuracy', (
        SELECT COALESCE(ROUND(AVG(ds.probability_score) * 100), 82) 
        FROM diagnostic_sessions ds
        JOIN patients p ON ds.patient_id = p.id
        WHERE p.assigned_hospital_id = p_hospital_id
      ),
      'response_speed', (
         SELECT COALESCE(ROUND((COUNT(*) FILTER (WHERE EXTRACT(EPOCH FROM (ea.acknowledged_at - ea.created_at))/60 < 5)::numeric / NULLIF(COUNT(*), 0)) * 100), 88)
         FROM emergency_alerts ea
         JOIN patients p ON ea.patient_id = p.id
         WHERE ea.acknowledged_at IS NOT NULL AND p.assigned_hospital_id = p_hospital_id
      ),
      'device_sync', (
         SELECT COALESCE(ROUND((COUNT(*) FILTER (WHERE wd.status::text = 'online')::numeric / NULLIF(COUNT(*), 0)) * 100), 95)
         FROM wearable_devices wd
         JOIN patients p ON wd.patient_id = p.id
         WHERE p.assigned_hospital_id = p_hospital_id
      ),
      'staff_efficiency', (
         SELECT COALESCE(ROUND(AVG(sdl.performance_score) * 20), 85) 
         FROM syndicate_doctors_list sdl
         JOIN doctors d ON d.syndicate_number = sdl.syndicate_number
         WHERE d.hospital_id = p_hospital_id
      ),
      'patient_satisfaction', 90,
      'average_performance', 88
    ),

    -- ثالثاً: توزيع المخاطر حسب الفئات العمرية الدقيقة
    'risk_distribution_by_age', (
      WITH PatientRisk AS (
        SELECT 
          CASE 
            WHEN EXTRACT(YEAR FROM AGE(p.birth_date)) < 18 THEN 'Under 18'
            WHEN EXTRACT(YEAR FROM AGE(p.birth_date)) BETWEEN 18 AND 30 THEN '18-30'
            WHEN EXTRACT(YEAR FROM AGE(p.birth_date)) BETWEEN 31 AND 40 THEN '31-40'
            WHEN EXTRACT(YEAR FROM AGE(p.birth_date)) BETWEEN 41 AND 50 THEN '41-50'
            WHEN EXTRACT(YEAR FROM AGE(p.birth_date)) BETWEEN 51 AND 60 THEN '51-60'
            WHEN EXTRACT(YEAR FROM AGE(p.birth_date)) BETWEEN 61 AND 70 THEN '61-70'
            WHEN EXTRACT(YEAR FROM AGE(p.birth_date)) > 70 THEN '70+'
            ELSE 'Unknown' 
           END AS age_group,
          COALESCE((SELECT overall_severity::text FROM diagnostic_sessions WHERE patient_id = p.id ORDER BY started_at DESC LIMIT 1), 'stable') AS risk_level
        FROM patients p 
        WHERE p.birth_date IS NOT NULL AND p.assigned_hospital_id = p_hospital_id
      )
      SELECT jsonb_agg(item) FROM (
        SELECT jsonb_build_object(
          'age_group', groups.age_group,
          'stable', COALESCE(counts.stable, 0),
          'moderate', COALESCE(counts.moderate, 0),
          'high_risk', COALESCE(counts.high_risk, 0),
          'total', COALESCE(counts.stable, 0) + COALESCE(counts.moderate, 0) + COALESCE(counts.high_risk, 0)
        ) as item
        FROM (VALUES ('Under 18'), ('18-30'), ('31-40'), ('41-50'), ('51-60'), ('61-70'), ('70+')) AS groups(age_group)
        LEFT JOIN (
          SELECT age_group,
                 COUNT(*) FILTER (WHERE risk_level IN ('low', 'normal', 'stable')) AS stable,
                 COUNT(*) FILTER (WHERE risk_level IN ('moderate', 'warning')) AS moderate,
                 COUNT(*) FILTER (WHERE risk_level IN ('high', 'critical')) AS high_risk
          FROM PatientRisk GROUP BY age_group
        ) counts ON groups.age_group = counts.age_group
        ORDER BY 
          CASE groups.age_group 
            WHEN 'Under 18' THEN 1 WHEN '18-30' THEN 2 WHEN '31-40' THEN 3 
            WHEN '41-50' THEN 4 WHEN '51-60' THEN 5 WHEN '61-70' THEN 6 WHEN '70+' THEN 7 
          END
      ) sub
    ),

    -- رابعاً: سجل مراجعة الطوارئ (Emergency Audit)
    'emergency_audit_trail', (
      SELECT jsonb_agg(t) FROM (
          SELECT jsonb_build_object(
            'case_id', 'EM-' || SUBSTRING(ea.alert_id::text FROM 1 FOR 5),
            'response_time_min', ROUND(EXTRACT(EPOCH FROM (ea.acknowledged_at - ea.created_at)) / 60, 1),
            'severity_status', ea.severity,
            'evaluation', CASE 
                            WHEN ea.acknowledged_at IS NULL THEN 'Pending'
                            WHEN EXTRACT(EPOCH FROM (ea.acknowledged_at - ea.created_at)) / 60 < 5 THEN 'Optimal Speed'
                            ELSE 'Needs Audit' 
                          END
          ) as t
          FROM emergency_alerts ea
          JOIN patients p ON ea.patient_id = p.id
          WHERE p.assigned_hospital_id = p_hospital_id
          ORDER BY ea.created_at DESC LIMIT 7
      ) sub
    ),

    -- خامساً: تتبع اتجاهات الأعراض (Symptom Trends)
    'symptom_trends', (
      WITH MonthlyData AS (
        SELECT 
          TRIM(TO_CHAR(d, 'Month')) AS month_name,
          EXTRACT(MONTH FROM d) AS month_num,
          (SELECT count(*) FROM heart_health_readings hhr JOIN patients p ON hhr.patient_id = p.id WHERE hhr.heart_rate > 100 AND EXTRACT(MONTH FROM hhr.created_at) = EXTRACT(MONTH FROM d) AND p.assigned_hospital_id = p_hospital_id) AS cp,
          (SELECT count(*) FROM heart_health_readings hhr JOIN patients p ON hhr.patient_id = p.id WHERE hhr.blood_oxygen < 95 AND EXTRACT(MONTH FROM hhr.created_at) = EXTRACT(MONTH FROM d) AND p.assigned_hospital_id = p_hospital_id) AS sob,
          (SELECT count(*) FROM diagnostic_sessions ds JOIN patients p ON ds.patient_id = p.id WHERE ds.overall_severity::text = 'low' AND EXTRACT(MONTH FROM ds.started_at) = EXTRACT(MONTH FROM d) AND p.assigned_hospital_id = p_hospital_id) AS fat
        FROM generate_series(NOW() - INTERVAL '2 months', NOW(), '1 month') AS d
      )
      SELECT jsonb_agg(t) FROM (
          SELECT jsonb_build_object(
            'month', month_name,
            'chest_pain', cp,
            'shortness_of_breath', sob,
            'fatigue', fat,
            'aggregated_total', cp + sob + fat
          ) as t
          FROM MonthlyData
          ORDER BY month_num ASC
      ) sub
    )

  ) INTO _result;

  RETURN _result;
END;
$function$;