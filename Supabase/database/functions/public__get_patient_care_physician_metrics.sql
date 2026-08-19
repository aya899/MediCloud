-- =============================================================================
-- Function: public.get_patient_care_physician_metrics
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_patient_care_physician_metrics(p_hospital_id text)
 RETURNS json
 LANGUAGE plpgsql
AS $function$
DECLARE v_result JSON;
BEGIN
  SELECT json_build_object(
    'summary', json_build_object(
      'hospital_name',  h.name,
      'month',          TO_CHAR(NOW() - INTERVAL '1 month', 'Mon YYYY'),
      'total_doctors',  stats.total_doctors,
      'total_patients', stats.total_patients,
      'care_plans',     stats.care_plans,
      'emergencies',    stats.emergencies,
      'lab_results',    stats.lab_results
    ),
    'chart_data', COALESCE((
      SELECT json_agg(json_build_object('label', 'Dr. ' || cd.last_name, 'patients', cd.patients, 'care_plans', cd.care_plans))
      FROM (
        SELECT
          doc2.doctor_id,
          doc2.last_name,
          COUNT(DISTINCT pat2.id) AS patients,
          COUNT(DISTINCT cp2.id)  AS care_plans
        FROM doctors doc2
        LEFT JOIN patients pat2 ON pat2.assigned_doctor_id = doc2.doctor_id
        LEFT JOIN care_plans cp2 ON cp2.doctor_id = doc2.doctor_id
          AND cp2.created_at >= DATE_TRUNC('month', NOW() - INTERVAL '1 month')
        WHERE doc2.hospital_id = p_hospital_id
        GROUP BY doc2.doctor_id, doc2.last_name
      ) cd
    ), '[]'::json),
    'rows', COALESCE((
      SELECT json_agg(json_build_object(
        'doctor',        'Dr. ' || rd.first_name || ' ' || rd.last_name,
        'specialty',     rd.specialty,
        'patients',      rd.patients,
        'care_plans',    rd.care_plans,
        'er_dispatches', rd.er_dispatches
      ) ORDER BY rd.patients DESC)
      FROM (
        SELECT
          doc3.doctor_id,
          doc3.first_name,
          doc3.last_name,
          COALESCE(sdl.specialization, '—') AS specialty,
          COUNT(DISTINCT pat3.id)           AS patients,
          COUNT(DISTINCT cp3.id)            AS care_plans,
          COUNT(DISTINCT ea2.alert_id)      AS er_dispatches
        FROM doctors doc3
        LEFT JOIN syndicate_doctors_list sdl ON sdl.syndicate_number = doc3.syndicate_number
        LEFT JOIN patients pat3 ON pat3.assigned_doctor_id = doc3.doctor_id
        LEFT JOIN care_plans cp3 ON cp3.doctor_id = doc3.doctor_id
          AND cp3.created_at >= DATE_TRUNC('month', NOW() - INTERVAL '1 month')
        LEFT JOIN emergency_alerts ea2 ON ea2.patient_id = pat3.id
          AND ea2.created_at >= DATE_TRUNC('month', NOW() - INTERVAL '1 month')
        WHERE doc3.hospital_id = p_hospital_id
        GROUP BY doc3.doctor_id, doc3.first_name, doc3.last_name, sdl.specialization
      ) rd
    ), '[]'::json)
  )
  INTO v_result
  FROM hospitals h
  LEFT JOIN LATERAL (
    SELECT
      --        No more invalid FULL OUTER JOIN with a non-equality condition.
      (SELECT COUNT(*) FROM doctors WHERE hospital_id = p_hospital_id)                AS total_doctors,
      (SELECT COUNT(*) FROM patients WHERE assigned_hospital_id = p_hospital_id)      AS total_patients,
      (SELECT COUNT(*) FROM care_plans cp
        WHERE cp.doctor_id IN (SELECT doctor_id FROM doctors WHERE hospital_id = p_hospital_id)
        AND cp.created_at >= DATE_TRUNC('month', NOW() - INTERVAL '1 month'))         AS care_plans,
      (SELECT COUNT(*) FROM emergency_alerts ea
        WHERE ea.patient_id IN (SELECT id FROM patients WHERE assigned_hospital_id = p_hospital_id)
        AND ea.created_at >= DATE_TRUNC('month', NOW() - INTERVAL '1 month'))         AS emergencies,
      (SELECT COUNT(*) FROM lab_results lr
        WHERE lr.hospital_id = p_hospital_id
        AND lr.created_at >= DATE_TRUNC('month', NOW() - INTERVAL '1 month'))         AS lab_results
  ) stats ON TRUE
  WHERE h.hospital_id = p_hospital_id;

  RETURN v_result;
END;
$function$;