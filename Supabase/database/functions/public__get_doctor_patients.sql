-- =============================================================================
-- Function: public.get_doctor_patients
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_doctor_patients(p_search text DEFAULT NULL::text, p_limit integer DEFAULT 20, p_offset integer DEFAULT 0)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_doctor_id UUID;
  v_patients  JSON;
  v_total     INTEGER;
BEGIN
  -- Identify caller as a doctor
  SELECT doctor_id INTO v_doctor_id
  FROM doctors WHERE doctor_id = auth.uid();

  IF v_doctor_id IS NULL THEN
    RETURN json_build_object('success', false, 'error', 'Doctor not found');
  END IF;

  -- Total count for pagination
  SELECT COUNT(*) INTO v_total
  FROM patients p
  WHERE p.assigned_doctor_id = v_doctor_id
    AND (
      p_search IS NULL OR
      LOWER(p.first_name || ' ' || p.last_name) LIKE LOWER('%' || p_search || '%') OR
      p.national_id LIKE '%' || p_search || '%'
    );

  -- Patient rows
  SELECT json_agg(
    json_build_object(
      'patientId', p.id,
      'firstName',         p.first_name,
      'lastName',          p.last_name,
      'nationalId',        p.national_id,
      'phone',             p.phone_number,
      'bloodType',         p.blood_type,
      'age',               DATE_PART('year', AGE(p.birth_date))::INT,
      'gender',            p.gender,
      'hasDiabetes',       p.has_diabetes,
      'hasHypertension',   p.has_hypertension,
      'isSmoker',          p.is_smoker,
      'cholesterolLevel',  p.cholesterol_level,
      'restingBpSystolic', p.resting_bp_systolic,

      -- latest lab result date so doctor knows when last test was
      'latestLabResult', (
        SELECT tested_at FROM lab_results
        WHERE patient_id = p.id
        ORDER BY tested_at DESC
        LIMIT 1
      ),

      -- total lab results count
      'labResultsCount', (
        SELECT COUNT(*) FROM lab_results
        WHERE patient_id = p.id
      ),

      -- total care plans count
      'carePlansCount', (
        SELECT COUNT(*) FROM care_plans
        WHERE patient_id = p.id
      ),

      -- assigned hospital
      'hospital', json_build_object(
        'hospitalId', h.hospital_id,
        'name',       h.name
      )
    )
    ORDER BY p.first_name
  )
  INTO v_patients
  FROM patients p
  LEFT JOIN hospitals h ON h.hospital_id = p.assigned_hospital_id
  WHERE p.assigned_doctor_id = v_doctor_id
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