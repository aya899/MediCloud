-- =============================================================================
-- Function: public.get_emergency_alert_report
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_emergency_alert_report(p_patient_id uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
  v_result JSON;
BEGIN
  SELECT json_build_object(

    -- summary 
    'summary', json_build_object(
      'patient_name',  pat.first_name || ' ' || pat.last_name,
      'doctor_id',     doc.doctor_id,
      'doctor_name',   'Dr. ' || doc.first_name || ' ' || doc.last_name,
      'hospital_id',   h.hospital_id,
      'hospital',      h.name,
      'report_date',   TO_CHAR(
                         (CURRENT_TIMESTAMP AT TIME ZONE 'Africa/Cairo') - INTERVAL '1 day',
                         'DD Mon YYYY'
                       ),
      'total_alerts',  stats.total_alerts,
      'critical',      stats.critical,
      'warning',       stats.warning,
      'resolved',      stats.resolved
    ),

    -- Figure 1 / Table 1 — hourly timeline 
    'chart_data', COALESCE((
      SELECT json_agg(
        json_build_object(
          'label',    chart_sub.h_label,
          'critical', chart_sub.crit_cnt,
          'warning',  chart_sub.warn_cnt
        )
      )
      FROM (
        SELECT
          TO_CHAR(
            DATE_TRUNC('hour', ea2.created_at AT TIME ZONE 'Africa/Cairo'),
            'HH24:00'
          )                                                        AS h_label,
          COUNT(*) FILTER (WHERE ea2.severity = 'critical')       AS crit_cnt,
          COUNT(*) FILTER (WHERE ea2.severity = 'warning')        AS warn_cnt
        FROM emergency_alerts ea2
        WHERE ea2.patient_id = p_patient_id
          AND ea2.created_at >= (
                NOW() AT TIME ZONE 'Africa/Cairo' - INTERVAL '24 hours'
              ) AT TIME ZONE 'Africa/Cairo'
        GROUP BY DATE_TRUNC('hour', ea2.created_at AT TIME ZONE 'Africa/Cairo')
        ORDER BY DATE_TRUNC('hour', ea2.created_at AT TIME ZONE 'Africa/Cairo')
      ) chart_sub
    ), '[]'::json),

    -- Figure 2 / Table 2 — severity distribution
    'severity_distribution', COALESCE((
      SELECT json_agg(
        json_build_object(
          'label', INITCAP(sd.severity),
          'value', sd.cnt
        )
        ORDER BY sd.severity
      )
      FROM (
        SELECT
          severity,
          COUNT(*) AS cnt
        FROM emergency_alerts
        WHERE patient_id = p_patient_id
          AND created_at >= (
                NOW() AT TIME ZONE 'Africa/Cairo' - INTERVAL '24 hours'
              ) AT TIME ZONE 'Africa/Cairo'
        GROUP BY severity
      ) sd
    ), '[]'::json),

    --  alerts grouped by type 
    'alert_type_stats', COALESCE((
      SELECT json_agg(
        json_build_object(
          'type',     ts.alert_type,
          'critical', ts.crit_cnt,
          'warning',  ts.warn_cnt,
          'total',    ts.crit_cnt + ts.warn_cnt
        )
        ORDER BY (ts.crit_cnt + ts.warn_cnt) DESC
      )
      FROM (
        SELECT
          alert_type,
          COUNT(*) FILTER (WHERE severity = 'critical') AS crit_cnt,
          COUNT(*) FILTER (WHERE severity = 'warning')  AS warn_cnt
        FROM emergency_alerts
        WHERE patient_id = p_patient_id
          AND created_at >= (
                NOW() AT TIME ZONE 'Africa/Cairo' - INTERVAL '24 hours'
              ) AT TIME ZONE 'Africa/Cairo'
        GROUP BY alert_type
      ) ts
    ), '[]'::json),

    -- ── Table 4->full alert log 
    'rows', COALESCE((
      SELECT json_agg(
        json_build_object(
          'time',     TO_CHAR(ea3.created_at AT TIME ZONE 'Africa/Cairo', 'HH12:MI AM'),
          'severity', INITCAP(ea3.severity),
          'trigger',  ea3.alert_type,
          'hr',       (ea3.trigger_value->>'heart_rate')::int,
          'spo2',     (ea3.trigger_value->>'spo2')::numeric,
          'decision', COALESCE(ea3.acknowledged_by, 'Pending'),
          'status',   CASE WHEN ea3.is_acknowledged THEN 'Resolved' ELSE 'Active' END
        )
        ORDER BY ea3.created_at DESC
      )
      FROM emergency_alerts ea3
      WHERE ea3.patient_id = p_patient_id
        AND ea3.created_at >= (
              NOW() AT TIME ZONE 'Africa/Cairo' - INTERVAL '24 hours'
            ) AT TIME ZONE 'Africa/Cairo'
    ), '[]'::json)

  )
  INTO v_result
  FROM patients pat
  LEFT JOIN doctors  doc ON doc.doctor_id   = pat.assigned_doctor_id
  LEFT JOIN hospitals h  ON h.hospital_id   = pat.assigned_hospital_id
  LEFT JOIN LATERAL (
    SELECT
      COUNT(*)                                           AS total_alerts,
      COUNT(*) FILTER (WHERE severity = 'critical')     AS critical,
      COUNT(*) FILTER (WHERE severity = 'warning')      AS warning,
      COUNT(*) FILTER (WHERE is_acknowledged = TRUE)    AS resolved
    FROM emergency_alerts
    WHERE patient_id = p_patient_id
      AND created_at >= (
            NOW() AT TIME ZONE 'Africa/Cairo' - INTERVAL '24 hours'
          ) AT TIME ZONE 'Africa/Cairo'
  ) stats ON TRUE
  WHERE pat.id = p_patient_id;

  RETURN v_result;
END;
$function$;