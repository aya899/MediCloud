-- =============================================================================
-- Function: public.get_hospital_patients
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_hospital_patients(p_search text DEFAULT NULL::text, p_limit integer DEFAULT 20, p_offset integer DEFAULT 0)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_hospital_id TEXT;
  v_patients    JSON;
  v_total       INTEGER;
BEGIN
  SELECT hospital_id INTO v_hospital_id
  FROM hospitals WHERE auth_id = auth.uid();

  IF v_hospital_id IS NULL THEN
    RETURN json_build_object('success', false, 'error', 'Hospital not found');
  END IF;

  SELECT COUNT(*) INTO v_total
  FROM patients p
  WHERE p.assigned_hospital_id = v_hospital_id
    AND (
      p_search IS NULL OR
      LOWER(p.first_name || ' ' || p.last_name) LIKE LOWER('%' || p_search || '%') OR
      p.national_id LIKE '%' || p_search || '%'
    );

  SELECT json_agg(
    json_build_object(
      'patientId',       p.id,
      'firstName',       p.first_name,
      'lastName',        p.last_name,
      'nationalId',      p.national_id,
      'phone',           p.phone_number,
      'bloodType',       p.blood_type,
      'age',             DATE_PART('year', AGE(p.birth_date))::INT,
      'gender',          p.gender,
      'assignedDoctor',  json_build_object(
        'doctorId',  d.doctor_id,
        'firstName', d.first_name,
        'lastName',  d.last_name
      )
    )
    ORDER BY p.first_name
  )
  INTO v_patients
  FROM patients p
  LEFT JOIN doctors d ON d.doctor_id = p.assigned_doctor_id
  WHERE p.assigned_hospital_id = v_hospital_id
    AND (
      p_search IS NULL OR
      LOWER(p.first_name || ' ' || p.last_name) LIKE LOWER('%' || p_search || '%') OR
      p.national_id LIKE '%' || p_search || '%'
    )
  LIMIT p_limit OFFSET p_offset;

  RETURN json_build_object(
    'success',  true,
    'total',    v_total,
    'limit',    p_limit,
    'offset',   p_offset,
    'patients', COALESCE(v_patients, '[]'::JSON)
  );
END;
$function$;