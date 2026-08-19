-- =============================================================================
-- Function: public.get_weekly_wearable_connectivity
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_weekly_wearable_connectivity(p_doctor_id uuid DEFAULT NULL::uuid, p_hospital_id text DEFAULT NULL::text)
 RETURNS json
 LANGUAGE plpgsql
AS $function$
DECLARE v_result JSON;
BEGIN
  SELECT json_build_object(
    'summary', json_build_object(
      'report_week',     TO_CHAR((NOW() AT TIME ZONE 'Africa/Cairo') - INTERVAL '7 days', 'DD Mon') || ' – ' || TO_CHAR(NOW() AT TIME ZONE 'Africa/Cairo', 'DD Mon YYYY'),
      'total_devices',   stats.total_devices,
      'online',          stats.online,
      'offline',         stats.offline,
      'low_battery',     stats.low_battery,
      'avg_sync_gap_hr', stats.avg_sync_gap_hr
    ),
    'chart_data', COALESCE((
      SELECT json_agg(json_build_object('label', INITCAP(cd.status::text), 'value', cd.cnt))
      FROM (
        SELECT wd2.status, COUNT(*) AS cnt
        FROM wearable_devices wd2
        WHERE (p_doctor_id IS NULL OR wd2.patient_id IN (SELECT id FROM patients WHERE assigned_doctor_id = p_doctor_id))
          AND (p_hospital_id IS NULL OR wd2.patient_id IN (SELECT id FROM patients WHERE assigned_hospital_id = p_hospital_id))
        GROUP BY wd2.status
      ) cd
    ), '[]'::json),
    'rows', COALESCE((
      SELECT json_agg(json_build_object(
        'device',    wd3.device_name,
        'patient',   pat.first_name || ' ' || pat.last_name,
        'status',    INITCAP(wd3.status::text),
        'battery',   COALESCE(wd3.battery_level::text || '%', '—'),
        'last_sync', TO_CHAR(wd3.last_sync_at AT TIME ZONE 'Africa/Cairo', 'DD Mon HH24:MI'),
        'firmware',  COALESCE(wd3.firmware_version, '—')
      ) ORDER BY wd3.battery_level ASC NULLS LAST)
      FROM wearable_devices wd3
      JOIN patients pat ON pat.id = wd3.patient_id
      WHERE (p_doctor_id IS NULL OR wd3.patient_id IN (SELECT id FROM patients WHERE assigned_doctor_id = p_doctor_id))
        AND (p_hospital_id IS NULL OR wd3.patient_id IN (SELECT id FROM patients WHERE assigned_hospital_id = p_hospital_id))
    ), '[]'::json)
  )
  INTO v_result
  FROM (
    SELECT
      COUNT(*)                                          AS total_devices,
      COUNT(*) FILTER (WHERE wd.status = 'online')      AS online,
      COUNT(*) FILTER (WHERE wd.status = 'offline')     AS offline,
      COUNT(*) FILTER (WHERE wd.battery_level < 20)     AS low_battery,
      ROUND(AVG(EXTRACT(EPOCH FROM (NOW() - wd.last_sync_at)) / 3600)::numeric, 1) AS avg_sync_gap_hr
    FROM wearable_devices wd
    WHERE (p_doctor_id IS NULL OR wd.patient_id IN (SELECT id FROM patients WHERE assigned_doctor_id = p_doctor_id))
      AND (p_hospital_id IS NULL OR wd.patient_id IN (SELECT id FROM patients WHERE assigned_hospital_id = p_hospital_id))
  ) stats;

  RETURN v_result;
END;
$function$;