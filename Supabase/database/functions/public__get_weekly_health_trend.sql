-- =============================================================================
-- Function: public.get_weekly_health_trend
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_weekly_health_trend(p_patient_id uuid)
 RETURNS json
 LANGUAGE plpgsql
AS $function$
DECLARE v_result JSON;
BEGIN
  SELECT json_build_object(
    'summary', json_build_object(
      'patient_name',      pat.first_name || ' ' || pat.last_name,
      'week_start',        TO_CHAR((NOW() AT TIME ZONE 'Africa/Cairo') - INTERVAL '7 days', 'DD Mon YYYY'),
      'week_end',          TO_CHAR(NOW() AT TIME ZONE 'Africa/Cairo', 'DD Mon YYYY'),
      'avg_heart_rate',    stats.avg_heart_rate,
      'avg_spo2',          stats.avg_spo2,
      'total_emergencies', stats.total_emergencies,
      'chatbot_sessions',  stats.chatbot_sessions
    ),
    'chart_data', COALESCE((
      SELECT json_agg(json_build_object(
        'label',    TO_CHAR(d.day_b AT TIME ZONE 'Africa/Cairo', 'DD Mon'),
        'avg_hr',   d.avg_hr,
        'avg_spo2', d.avg_spo2
      ) ORDER BY d.day_b)
      FROM (
        SELECT
          DATE_TRUNC('day', hr.created_at AT TIME ZONE 'Africa/Cairo') AS day_b,
          ROUND(AVG(hr.heart_rate)::numeric, 1)    AS avg_hr,
          ROUND(AVG(hr.blood_oxygen)::numeric, 1)  AS avg_spo2
        FROM heart_health_readings hr
        WHERE hr.patient_id = p_patient_id
          AND hr.created_at >= NOW() - INTERVAL '7 days'
        GROUP BY DATE_TRUNC('day', hr.created_at AT TIME ZONE 'Africa/Cairo')
      ) d
    ), '[]'::json),
    'rows', COALESCE((
      SELECT json_agg(json_build_object(
        'day',       TO_CHAR(d2.day_b, 'DD Mon'),
        'avg_hr',    d2.avg_hr,
        'avg_spo2',  d2.avg_spo2,
        'warnings',  d2.warn_count,
        'criticals', d2.crit_count
      ) ORDER BY d2.day_b)
      FROM (
        SELECT
          DATE_TRUNC('day', hr2.created_at AT TIME ZONE 'Africa/Cairo') AS day_b,
          ROUND(AVG(hr2.heart_rate)::numeric, 1)   AS avg_hr,
          ROUND(AVG(hr2.blood_oxygen)::numeric, 1) AS avg_spo2,
          COUNT(*) FILTER (WHERE hr2.reading_status = 'warning')  AS warn_count,
          COUNT(*) FILTER (WHERE hr2.reading_status = 'critical') AS crit_count
        FROM heart_health_readings hr2
        WHERE hr2.patient_id = p_patient_id
          AND hr2.created_at >= NOW() - INTERVAL '7 days'
        GROUP BY DATE_TRUNC('day', hr2.created_at AT TIME ZONE 'Africa/Cairo')
      ) d2
    ), '[]'::json)
  )
  INTO v_result
  FROM patients pat
  LEFT JOIN LATERAL (
    SELECT
      ROUND(AVG(hr3.heart_rate)::numeric, 1)   AS avg_heart_rate,
      ROUND(AVG(hr3.blood_oxygen)::numeric, 1) AS avg_spo2,
      (SELECT COUNT(*) FROM emergency_alerts ea WHERE ea.patient_id = p_patient_id AND ea.created_at >= NOW() - INTERVAL '7 days')      AS total_emergencies,
      (SELECT COUNT(*) FROM diagnostic_sessions ds WHERE ds.patient_id = p_patient_id AND ds.started_at >= NOW() - INTERVAL '7 days')  AS chatbot_sessions
    FROM heart_health_readings hr3
    WHERE hr3.patient_id = p_patient_id
      AND hr3.created_at >= NOW() - INTERVAL '7 days'
  ) stats ON TRUE
  WHERE pat.id = p_patient_id;

  RETURN v_result;
END;
$function$;