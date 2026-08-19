-- =============================================================================
-- Function: public.daily_relative_notification_data
-- =============================================================================

CREATE OR REPLACE FUNCTION public.daily_relative_notification_data(p_patient_id uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
  v_patient_name  TEXT;
  v_avg_hr        NUMERIC;
  v_avg_spo2      NUMERIC;
  v_critical_cnt  BIGINT;
  v_warning_cnt   BIGINT;
  v_emerg_cnt     BIGINT;
  v_chart_data    JSON;
  v_relatives     JSON;
  v_rows          JSON;
BEGIN
  -- Patient name
  SELECT first_name || ' ' || last_name INTO v_patient_name
  FROM patients WHERE id = p_patient_id;

  -- Vitals aggregates
  SELECT
    ROUND(AVG(heart_rate)::numeric, 1),
    ROUND(AVG(blood_oxygen)::numeric, 1),
    COUNT(*) FILTER (WHERE reading_status::text = 'critical'),
    COUNT(*) FILTER (WHERE reading_status::text = 'warning')
  INTO v_avg_hr, v_avg_spo2, v_critical_cnt, v_warning_cnt
  FROM heart_health_readings                        
  WHERE patient_id = p_patient_id
    AND created_at >= NOW() - INTERVAL '24 hours';

  -- Emergency count
  SELECT COUNT(*) INTO v_emerg_cnt
  FROM emergency_alerts
  WHERE patient_id = p_patient_id
    AND created_at >= NOW() - INTERVAL '24 hours';

  -- Chart data: hourly averages
  SELECT json_agg(
    json_build_object(
      'label',      hour_label,
      'heart_rate', avg_hr,
      'spo2',       avg_spo2
    ) ORDER BY hour_bucket
  ) INTO v_chart_data
  FROM (
    SELECT
      DATE_TRUNC('hour', created_at)                                              AS hour_bucket,
      TO_CHAR(DATE_TRUNC('hour', created_at AT TIME ZONE 'Africa/Cairo'), 'HH24:00') AS hour_label,
      ROUND(AVG(heart_rate)::numeric, 1)                                         AS avg_hr,
      ROUND(AVG(blood_oxygen)::numeric, 1)                                       AS avg_spo2
    FROM heart_health_readings                        
    WHERE patient_id = p_patient_id
      AND created_at >= NOW() - INTERVAL '24 hours'
    GROUP BY DATE_TRUNC('hour', created_at),
             DATE_TRUNC('hour', created_at AT TIME ZONE 'Africa/Cairo')
  ) hourly;

  -- Relatives who opted in to daily updates
  SELECT json_agg(json_build_object('name', relative_name, 'email', relative_email))
  INTO v_relatives
  FROM patient_relatives
  WHERE patient_id = p_patient_id
    AND receive_daily_updates = TRUE
    AND relative_email IS NOT NULL;

  -- Latest 10 readings (most recent first)
  SELECT json_agg(row_obj) INTO v_rows
  FROM (
    SELECT json_build_object(
      'time',   TO_CHAR(created_at AT TIME ZONE 'Africa/Cairo', 'HH24:MI'),
      'hr',     heart_rate,
      'spo2',   blood_oxygen,
      'status', INITCAP(reading_status::text)
    ) AS row_obj
    FROM heart_health_readings                       
    WHERE patient_id = p_patient_id
      AND created_at >= NOW() - INTERVAL '24 hours'
    ORDER BY created_at DESC
    LIMIT 10
  ) sub;

  RETURN json_build_object(
    'summary', json_build_object(
      'patient_name',   v_patient_name,
      'date',           TO_CHAR((NOW() AT TIME ZONE 'Africa/Cairo')::date, 'DD Mon YYYY'),
      'avg_heart_rate', v_avg_hr,
      'avg_spo2',       v_avg_spo2,
      'overall_status', CASE
        WHEN v_critical_cnt > 0 THEN 'Critical Events Detected'
        WHEN v_warning_cnt  > 0 THEN 'Warning Events Detected'
        ELSE 'All Normal'
      END,
      'emergencies',    v_emerg_cnt
    ),
    'chart_data', v_chart_data,
    'relatives',  v_relatives,
    'rows',       v_rows
  );
END;
$function$;