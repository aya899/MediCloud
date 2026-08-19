-- =============================================================================
-- Function: public.get_hospital_daily_operations
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_hospital_daily_operations(p_hospital_id text)
 RETURNS json
 LANGUAGE plpgsql
AS $function$
DECLARE v_result JSON;
BEGIN
  SELECT json_build_object(
    'summary', json_build_object(
      'hospital',       h.name,
      'report_date',    TO_CHAR((CURRENT_TIMESTAMP AT TIME ZONE 'Africa/Cairo'), 'DD Mon YYYY'),
      'total_visits',   stats.total_visits,
      'dispatched',     stats.dispatched,
      'en_route',       stats.en_route,
      'cancelled',      stats.cancelled,
      'active_doctors', doc_stats.active_doctors
    ),
    'chart_data', COALESCE((
      SELECT json_agg(json_build_object('label', INITCAP(REPLACE(cd.status,'_',' ')), 'value', cd.cnt))
      FROM (
        SELECT status, COUNT(*) AS cnt
        FROM hospital_visits
        WHERE hospital_id = p_hospital_id
          AND created_at >= NOW() AT TIME ZONE 'Africa/Cairo' - INTERVAL '24 hours'
        GROUP BY status
      ) cd
    ), '[]'::json),
    'rows', COALESCE((
      SELECT json_agg(
        json_build_object(
          'time',     TO_CHAR(hv.created_at AT TIME ZONE 'Africa/Cairo', 'HH12:MI AM'),
          'patient',  pat.first_name || ' ' || pat.last_name,
          'doctor',   'Dr. ' || doc.first_name || ' ' || doc.last_name,
          'status',   INITCAP(REPLACE(hv.status,'_',' ')),
          'phase',    COALESCE(INITCAP(REPLACE(ad.phase,'_',' ')), '—'),
          'eta_min',  COALESCE(ad.eta_minutes::text, '—'),
          'dist_km',  COALESCE(ROUND(ad.distance_remaining_km::numeric,1)::text, '—')
        )
        ORDER BY hv.created_at DESC
      )
      FROM hospital_visits hv
      JOIN patients pat ON pat.id = hv.patient_id
      LEFT JOIN doctors doc ON doc.doctor_id = hv.doctor_id
      LEFT JOIN ambulance_dispatches ad ON ad.visit_id = hv.visit_id
      WHERE hv.hospital_id = p_hospital_id
        AND hv.created_at >= NOW() AT TIME ZONE 'Africa/Cairo' - INTERVAL '24 hours'
    ), '[]'::json)
  )
  INTO v_result
  FROM hospitals h
  -- visit counts (no nested aggregates here)
  LEFT JOIN LATERAL (
    SELECT
      COUNT(*)                                                                     AS total_visits,
      COUNT(*) FILTER (WHERE status = 'ambulance_dispatched')                     AS dispatched,
      COUNT(*) FILTER (WHERE status = 'ambulance_en_route')                       AS en_route,
      COUNT(*) FILTER (WHERE status = 'cancelled')                                AS cancelled
    FROM hospital_visits
    WHERE hospital_id = p_hospital_id
      AND created_at >= NOW() AT TIME ZONE 'Africa/Cairo' - INTERVAL '24 hours'
  ) stats ON TRUE
  LEFT JOIN LATERAL (
    SELECT COUNT(DISTINCT doctor_id) AS active_doctors
    FROM hospital_visits
    WHERE hospital_id = p_hospital_id
      AND created_at >= NOW() AT TIME ZONE 'Africa/Cairo' - INTERVAL '24 hours'
      AND doctor_id IS NOT NULL
  ) doc_stats ON TRUE
  WHERE h.hospital_id = p_hospital_id;

  RETURN v_result;
END;
$function$;