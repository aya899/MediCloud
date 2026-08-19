-- =============================================================================
-- Function: public.get_hospital_emergency_log
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_hospital_emergency_log(p_hospital_id text)
 RETURNS json
 LANGUAGE plpgsql
AS $function$
DECLARE v_result JSON;
BEGIN
  SELECT json_build_object(
    'summary', json_build_object(
      'hospital',      h.name,
      'report_date',   TO_CHAR((CURRENT_TIMESTAMP AT TIME ZONE 'Africa/Cairo'), 'DD Mon YYYY'),
      'total_alerts',  stats.total_alerts,
      'critical',      stats.critical,
      'warning',       stats.warning,
      'resolved',      stats.resolved,
      'active',        stats.active
    ),
    -- ✅ FIX: COUNT aggregates grouped in inner subquery cd, json_agg wraps on top
    'chart_data', COALESCE((
      SELECT json_agg(json_build_object(
        'label',    cd.hour_label,
        'critical', cd.critical,
        'warning',  cd.warning
      ) ORDER BY cd.hour_bucket)
      FROM (
        SELECT
          DATE_TRUNC('hour', ea2.created_at AT TIME ZONE 'Africa/Cairo') AS hour_bucket,
          TO_CHAR(DATE_TRUNC('hour', ea2.created_at AT TIME ZONE 'Africa/Cairo'), 'HH24:00') AS hour_label,
          COUNT(*) FILTER (WHERE ea2.severity = 'critical') AS critical,
          COUNT(*) FILTER (WHERE ea2.severity = 'warning')  AS warning
        FROM emergency_alerts ea2
        JOIN patients p2 ON p2.id = ea2.patient_id
        WHERE p2.assigned_hospital_id = p_hospital_id
          AND ea2.created_at >= NOW() AT TIME ZONE 'Africa/Cairo' - INTERVAL '24 hours'
        GROUP BY DATE_TRUNC('hour', ea2.created_at AT TIME ZONE 'Africa/Cairo')
      ) cd
    ), '[]'::json),
    'severity_distribution', COALESCE((
      SELECT json_agg(json_build_object('label', INITCAP(sd.severity), 'value', sd.cnt))
      FROM (
        SELECT ea3.severity, COUNT(*) AS cnt
        FROM emergency_alerts ea3
        JOIN patients p3 ON p3.id = ea3.patient_id
        WHERE p3.assigned_hospital_id = p_hospital_id
          AND ea3.created_at >= NOW() AT TIME ZONE 'Africa/Cairo' - INTERVAL '24 hours'
        GROUP BY ea3.severity
      ) sd
    ), '[]'::json),
    'rows', COALESCE((
      SELECT json_agg(
        json_build_object(
          'time',      TO_CHAR(ea.created_at AT TIME ZONE 'Africa/Cairo', 'HH12:MI AM'),
          'patient',   pat.first_name || ' ' || pat.last_name,
          'trigger',   ea.alert_type,
          'severity',  INITCAP(ea.severity),
          'hr',        (ea.trigger_value->>'heart_rate')::int,
          'spo2',      (ea.trigger_value->>'spo2')::numeric,
          'status',    CASE WHEN ea.is_acknowledged THEN 'Resolved' ELSE 'Active' END,
          'acked_by',  COALESCE(ea.acknowledged_by_name, '—')
        )
        ORDER BY ea.created_at DESC
      )
      FROM emergency_alerts ea
      JOIN patients pat ON pat.id = ea.patient_id
      WHERE pat.assigned_hospital_id = p_hospital_id
        AND ea.created_at >= NOW() AT TIME ZONE 'Africa/Cairo' - INTERVAL '24 hours'
    ), '[]'::json)
  )
  INTO v_result
  FROM hospitals h
  LEFT JOIN LATERAL (
    SELECT
      COUNT(*)                                                AS total_alerts,
      COUNT(*) FILTER (WHERE ea4.severity = 'critical')      AS critical,
      COUNT(*) FILTER (WHERE ea4.severity = 'warning')       AS warning,
      COUNT(*) FILTER (WHERE ea4.is_acknowledged = TRUE)     AS resolved,
      COUNT(*) FILTER (WHERE ea4.is_acknowledged = FALSE)    AS active
    FROM emergency_alerts ea4
    JOIN patients p4 ON p4.id = ea4.patient_id
    WHERE p4.assigned_hospital_id = p_hospital_id
      AND ea4.created_at >= NOW() AT TIME ZONE 'Africa/Cairo' - INTERVAL '24 hours'
  ) stats ON TRUE
  WHERE h.hospital_id = p_hospital_id;

  RETURN v_result;
END;
$function$;