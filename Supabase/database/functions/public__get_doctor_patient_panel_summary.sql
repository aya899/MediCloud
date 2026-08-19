-- =============================================================================
-- Function: public.get_doctor_patient_panel_summary
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_doctor_patient_panel_summary(p_doctor_id uuid)
 RETURNS json
 LANGUAGE plpgsql
AS $function$
DECLARE v_result JSON;
BEGIN
  SELECT json_build_object(
    'summary', json_build_object(
      'doctor_name',         'Dr. ' || d.first_name || ' ' || d.last_name,
      'specialization',      COALESCE(d.bio, '—'),
      'total_patients',      stats.total_patients,
      'critical_patients',   stats.critical_patients,
      'week_emergencies',    stats.week_emergencies,
      'unsigned_care_plans', stats.unsigned_care_plans
    ),
    'chart_data', COALESCE((
      SELECT json_agg(json_build_object('label', INITCAP(COALESCE(cd.status_label, 'No Data')), 'value', cd.cnt))
      FROM (
        SELECT lv.reading_status::text AS status_label, COUNT(*) AS cnt
        FROM patients p2
        LEFT JOIN LATERAL (
          SELECT reading_status FROM heart_health_readings
          WHERE patient_id = p2.id ORDER BY created_at DESC LIMIT 1
        ) lv ON TRUE
        WHERE p2.assigned_doctor_id = p_doctor_id
        GROUP BY lv.reading_status
      ) cd
    ), '[]'::json),
    'rows', COALESCE((
      SELECT json_agg(json_build_object(
        'patient',     p3.first_name || ' ' || p3.last_name,
        'last_vitals', TO_CHAR(lv3.created_at AT TIME ZONE 'Africa/Cairo', 'DD Mon HH24:MI'),
        'hr',          lv3.heart_rate,
        'spo2',        lv3.blood_oxygen,
        'status',      INITCAP(COALESCE(lv3.reading_status::text, 'No Data')),
        'care_plan',   CASE WHEN cp2.is_acknowledged THEN 'Signed' ELSE 'Pending' END
      ))
      FROM patients p3
      LEFT JOIN LATERAL (
        SELECT heart_rate, blood_oxygen, reading_status, created_at
        FROM heart_health_readings
        WHERE patient_id = p3.id ORDER BY created_at DESC LIMIT 1
      ) lv3 ON TRUE
      LEFT JOIN care_plans cp2 ON cp2.patient_id = p3.id AND cp2.doctor_id = p_doctor_id
      WHERE p3.assigned_doctor_id = p_doctor_id
    ), '[]'::json)
  )
  INTO v_result
  FROM doctors d
  LEFT JOIN LATERAL (
    SELECT
      COUNT(DISTINCT p.id)                                                     AS total_patients,
      COUNT(DISTINCT p.id) FILTER (WHERE lv4.reading_status = 'critical')      AS critical_patients,
      (SELECT COUNT(*) FROM emergency_alerts ea
        WHERE ea.patient_id IN (SELECT id FROM patients WHERE assigned_doctor_id = p_doctor_id)
        AND ea.created_at >= NOW() - INTERVAL '7 days')                        AS week_emergencies,
      (SELECT COUNT(*) FROM care_plans cp
        WHERE cp.doctor_id = p_doctor_id AND cp.is_acknowledged = FALSE)       AS unsigned_care_plans
    FROM patients p
    LEFT JOIN LATERAL (
      SELECT reading_status FROM heart_health_readings
      WHERE patient_id = p.id ORDER BY created_at DESC LIMIT 1
    ) lv4 ON TRUE
    WHERE p.assigned_doctor_id = p_doctor_id
  ) stats ON TRUE
  WHERE d.doctor_id = p_doctor_id;

  RETURN v_result;
END;
$function$;