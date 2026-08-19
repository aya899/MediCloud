-- =============================================================================
-- Function: public.get_hospital_patient_intake
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_hospital_patient_intake(p_hospital_id text)
 RETURNS json
 LANGUAGE plpgsql
AS $function$
DECLARE v_result JSON;
BEGIN
  SELECT json_build_object(
    'summary', json_build_object(
      'hospital_name',  h.name,
      'month',          TO_CHAR((NOW() AT TIME ZONE 'Africa/Cairo') - INTERVAL '1 month', 'Mon YYYY'),
      'total_requests', stats.total_requests,
      'approved',       stats.approved,
      'rejected',       stats.rejected,
      'pending',        stats.pending,
      'total_doctors',  stats.total_doctors
    ),
    'chart_data', COALESCE((
      SELECT json_agg(json_build_object('label', TO_CHAR(w.week_b AT TIME ZONE 'Africa/Cairo', 'DD Mon'), 'approved', w.approved_count, 'rejected', w.rejected_count) ORDER BY w.week_b)
      FROM (
        SELECT
          DATE_TRUNC('week', gs.slot) AS week_b,
          COUNT(pr2.request_id) FILTER (WHERE pr2.status = 'approved') AS approved_count,
          COUNT(pr2.request_id) FILTER (WHERE pr2.status = 'rejected') AS rejected_count
        FROM generate_series(
          DATE_TRUNC('month', NOW() - INTERVAL '1 month'),
          DATE_TRUNC('month', NOW()),
          INTERVAL '1 week'
        ) gs(slot)
        LEFT JOIN hospital_join_requests pr2
          ON pr2.hospital_id = p_hospital_id
          AND DATE_TRUNC('week', pr2.created_at) = DATE_TRUNC('week', gs.slot)
        GROUP BY DATE_TRUNC('week', gs.slot)
      ) w
    ), '[]'::json),
    'rows', COALESCE((
      SELECT json_agg(json_build_object(
        'doctor',   'Dr. ' || rd.first_name || ' ' || rd.last_name,
        'specialty', rd.specialty,
        'patients', rd.patients
      ) ORDER BY rd.patients DESC)
      FROM (
        SELECT
          doc.doctor_id,
          doc.first_name,
          doc.last_name,
          COALESCE(sdl.specialization, '—') AS specialty,
          COUNT(pat.id) AS patients
        FROM doctors doc
        LEFT JOIN syndicate_doctors_list sdl ON sdl.syndicate_number = doc.syndicate_number
        LEFT JOIN patients pat ON pat.assigned_doctor_id = doc.doctor_id
        WHERE doc.hospital_id = p_hospital_id
        GROUP BY doc.doctor_id, doc.first_name, doc.last_name, sdl.specialization
      ) rd
    ), '[]'::json)
  )
  INTO v_result
  FROM hospitals h
  LEFT JOIN LATERAL (
    SELECT
      COUNT(*)                                            AS total_requests,
      COUNT(*) FILTER (WHERE status = 'approved')         AS approved,
      COUNT(*) FILTER (WHERE status = 'rejected')         AS rejected,
      COUNT(*) FILTER (WHERE status = 'pending')          AS pending,
      (SELECT COUNT(*) FROM doctors WHERE hospital_id = p_hospital_id) AS total_doctors
    FROM hospital_join_requests
    WHERE hospital_id = p_hospital_id
      AND created_at >= DATE_TRUNC('month', NOW() - INTERVAL '1 month')
  ) stats ON TRUE
  WHERE h.hospital_id = p_hospital_id;

  RETURN v_result;
END;
$function$;