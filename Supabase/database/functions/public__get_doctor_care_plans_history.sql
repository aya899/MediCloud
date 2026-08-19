-- =============================================================================
-- Function: public.get_doctor_care_plans_history
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_doctor_care_plans_history(p_patient_id uuid DEFAULT NULL::uuid, p_limit integer DEFAULT 20, p_offset integer DEFAULT 0)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_doctor_id UUID;
  v_plans     JSON;
  v_total     INTEGER;
BEGIN
  SELECT doctor_id INTO v_doctor_id
  FROM doctors WHERE doctor_id = auth.uid();

  IF v_doctor_id IS NULL THEN
    RETURN json_build_object('success', false, 'error', 'Doctor not found');
  END IF;

  -- If filtering by patient, make sure they belong to this doctor
  IF p_patient_id IS NOT NULL AND NOT EXISTS (
    SELECT 1 FROM patients
    WHERE id = p_patient_id
      AND assigned_doctor_id = v_doctor_id
  ) THEN
    RETURN json_build_object('success', false, 'error', 'Patient not found or not assigned to you');
  END IF;

  SELECT COUNT(*) INTO v_total
  FROM care_plans cp
  WHERE cp.doctor_id  = v_doctor_id
    AND (p_patient_id IS NULL OR cp.patient_id = p_patient_id);

  SELECT json_agg(
    json_build_object(
      'planId',    cp.id,
      'pdfUrl',    cp.pdf_url,
      'createdAt', cp.created_at,
      'patient', json_build_object(
        'patientId', p.id,
        'firstName', p.first_name,
        'lastName',  p.last_name,
        'phone',     p.phone_number,
        'age',       DATE_PART('year', AGE(p.birth_date))::INT,
        'bloodType', p.blood_type
      )
    )
    ORDER BY cp.created_at DESC
  )
  INTO v_plans
  FROM care_plans cp
  JOIN patients p ON p.id = cp.patient_id
  WHERE cp.doctor_id  = v_doctor_id
    AND (p_patient_id IS NULL OR cp.patient_id = p_patient_id)
  LIMIT p_limit OFFSET p_offset;

  RETURN json_build_object(
    'success', true,
    'total',   v_total,
    'limit',   p_limit,
    'offset',  p_offset,
    'plans',   COALESCE(v_plans, '[]'::JSON)
  );
END;
$function$;