-- =============================================================================
-- Function: public.get_hospital_doctors
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_hospital_doctors(p_search text DEFAULT NULL::text, p_limit integer DEFAULT 20, p_offset integer DEFAULT 0)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_hospital_id TEXT;
  v_doctors     JSON;
  v_total       INTEGER;
BEGIN
  -- Identify caller's hospital
  SELECT hospital_id INTO v_hospital_id
  FROM hospitals WHERE auth_id = auth.uid();

  IF v_hospital_id IS NULL THEN
    RETURN json_build_object('success', false, 'error', 'Hospital not found');
  END IF;

  -- Total count for pagination
  SELECT COUNT(*) INTO v_total
  FROM doctors d
  WHERE d.hospital_id = v_hospital_id
    AND (
      p_search IS NULL OR
      LOWER(d.first_name || ' ' || d.last_name) LIKE LOWER('%' || p_search || '%') OR
      d.syndicate_number LIKE '%' || p_search || '%' OR
      d.phone_number LIKE '%' || p_search || '%'
    );

  -- Doctor rows
  SELECT json_agg(
    json_build_object(
      'doctorId',        d.doctor_id,
      'firstName',       d.first_name,
      'lastName',        d.last_name,
      'phone',           d.phone_number,
      'syndicateNumber', d.syndicate_number,
      'assignedPatients',(
        SELECT COUNT(*) FROM patients p
        WHERE p.assigned_doctor_id = d.doctor_id
      )
    )
    ORDER BY d.first_name
  )
  INTO v_doctors
  FROM doctors d
  WHERE d.hospital_id = v_hospital_id
    AND (
      p_search IS NULL OR
      LOWER(d.first_name || ' ' || d.last_name) LIKE LOWER('%' || p_search || '%') OR
      d.syndicate_number LIKE '%' || p_search || '%' OR
      d.phone_number LIKE '%' || p_search || '%'
    )
  LIMIT p_limit OFFSET p_offset;

  RETURN json_build_object(
    'success', true,
    'total',   v_total,
    'limit',   p_limit,
    'offset',  p_offset,
    'doctors', COALESCE(v_doctors, '[]'::JSON)
  );
END;
$function$;