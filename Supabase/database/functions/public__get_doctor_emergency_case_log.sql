-- =============================================================================
-- Function: public.get_doctor_emergency_case_log
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_doctor_emergency_case_log(p_doctor_id uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE v_result JSON;
BEGIN
  SELECT json_build_object(
    'summary', json_build_object(
      'doctor_name',    'Dr. ' || doc.first_name || ' ' || doc.last_name,
      'report_date',    TO_CHAR((CURRENT_TIMESTAMP AT TIME ZONE 'Africa/Cairo'), 'DD Mon YYYY'),
      'total_cases',    stats.total_cases,
      'critical',       stats.critical,
      'high',           stats.high,
      'medium',         stats.medium,
      'low',            stats.low
    ),
    'chart_data', COALESCE((
      SELECT json_agg(json_build_object('label', INITCAP(cd.severity_level), 'value', cd.cnt))
      FROM (
        SELECT severity_level, COUNT(*) AS cnt
        FROM doctor_emergency_dashboard
        WHERE assigned_doctor_id = p_doctor_id
        GROUP BY severity_level
      ) cd
    ), '[]'::json),
    'rows', COALESCE((
      SELECT json_agg(
        json_build_object(
          'time',     TO_CHAR(ded.started_at AT TIME ZONE 'Africa/Cairo', 'DD Mon HH12:MI AM'),
          'patient',  ded.patient_name,
          'trigger',  ded.trigger_source,
          'severity', INITCAP(ded.severity_level),
          'hr',       ded.live_hr,
          'spo2',     ded.live_spo2,
          'status',   INITCAP(REPLACE(ded.current_status, '_', ' ')),
          'symptoms', COALESCE(ded.symptoms_summary, '—')
        )
        ORDER BY ded.started_at DESC
      )
      FROM doctor_emergency_dashboard ded
      WHERE ded.assigned_doctor_id = p_doctor_id
    ), '[]'::json)
  )
  INTO v_result
  FROM doctors doc
  LEFT JOIN LATERAL (
    SELECT
      COUNT(*)                                                      AS total_cases,
      COUNT(*) FILTER (WHERE severity_level = 'critical')          AS critical,
      COUNT(*) FILTER (WHERE severity_level = 'high')              AS high,
      COUNT(*) FILTER (WHERE severity_level = 'medium')            AS medium,
      COUNT(*) FILTER (WHERE severity_level = 'low')               AS low
    FROM doctor_emergency_dashboard
    WHERE assigned_doctor_id = p_doctor_id
  ) stats ON TRUE
  WHERE doc.doctor_id = p_doctor_id;

  RETURN v_result;
END;
$function$;