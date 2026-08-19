-- =============================================================================
-- Function: public.get_daily_vitals_summary
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_daily_vitals_summary(p_patient_id uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
BEGIN
  RETURN (
    SELECT json_build_object(
      'summary', json_build_object(
        'patient_name',   p.first_name||' '||p.last_name,
        'date',           TO_CHAR(CURRENT_DATE AT TIME ZONE 'Africa/Cairo','DD Mon YYYY'),
        'total_readings', COUNT(v.id),
        'avg_heart_rate', ROUND(AVG(v.heart_rate)::numeric,1),
        'avg_spo2',       ROUND(AVG(v.blood_oxygen)::numeric,1),
        'normal_count',   COUNT(v.id) FILTER(WHERE v.reading_status='normal'),
        'warning_count',  COUNT(v.id) FILTER(WHERE v.reading_status='warning'),
        'critical_count', COUNT(v.id) FILTER(WHERE v.reading_status='critical')
      ),
      'chart_data', (
        SELECT json_agg(json_build_object(
          'label',      TO_CHAR(v2.created_at AT TIME ZONE 'Africa/Cairo','HH12:MI AM'),
          'heart_rate', v2.heart_rate,
          'spo2',       v2.blood_oxygen
        ) ORDER BY v2.created_at)
        FROM heart_health_readings v2
        WHERE v2.patient_id=p_patient_id AND v2.created_at>=NOW()-INTERVAL '24 hours'
      ),
      'rows', (
        SELECT json_agg(t ORDER BY t.created_at DESC)
        FROM (
          SELECT
            TO_CHAR(v3.created_at AT TIME ZONE 'Africa/Cairo','HH12:MI AM') as "time",
            v3.heart_rate,
            v3.blood_oxygen as spo2,
            INITCAP(v3.reading_status::text) as "status",
            v3.created_at
          FROM heart_health_readings v3
          WHERE v3.patient_id=p_patient_id AND v3.created_at>=NOW()-INTERVAL '24 hours'
          ORDER BY v3.created_at DESC
          LIMIT 20
        ) t
      )
    )
    FROM patients p
    LEFT JOIN heart_health_readings v ON v.patient_id=p.id AND v.created_at>=NOW()-INTERVAL '24 hours'
    WHERE p.id=p_patient_id GROUP BY p.first_name,p.last_name
  );
END;$function$;