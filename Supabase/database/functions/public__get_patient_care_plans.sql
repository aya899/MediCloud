-- =============================================================================
-- Function: public.get_patient_care_plans
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_patient_care_plans(p_patient_id uuid DEFAULT NULL::uuid, p_limit integer DEFAULT 20, p_offset integer DEFAULT 0)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_caller_id  UUID;
  v_patient_id UUID;
  v_plans      JSON;
  v_total      INTEGER;
BEGIN
  v_caller_id := auth.uid();

  IF EXISTS (SELECT 1 FROM patients WHERE id = v_caller_id) THEN
    v_patient_id := v_caller_id;

  ELSIF EXISTS (SELECT 1 FROM doctors WHERE doctor_id = v_caller_id) THEN
    IF p_patient_id IS NULL THEN
      RETURN json_build_object('success', false, 'error', 'patient_id is required for doctors');
    END IF;

    IF NOT EXISTS (
      SELECT 1 FROM patients
      WHERE id = p_patient_id
        AND assigned_doctor_id = v_caller_id
    ) THEN
      RETURN json_build_object('success', false, 'error', 'Patient not assigned to you');
    END IF;

    v_patient_id := p_patient_id;

  ELSE
    RETURN json_build_object('success', false, 'error', 'Unauthorized');
  END IF;

  -- Total count —> all doctors
  SELECT COUNT(*) INTO v_total
  FROM care_plans
  WHERE patient_id = v_patient_id;

  -- All care plans regardless of which doctor uploaded
  SELECT json_agg(
    json_build_object(
      'planId',    cp.id,
      'pdfUrl',    cp.pdf_url,
      'createdAt', cp.created_at,
      'doctor', json_build_object(
        'doctorId',  d.doctor_id,
        'firstName', d.first_name,
        'lastName',  d.last_name
      )
    )
    ORDER BY cp.created_at DESC
  )
  INTO v_plans
  FROM care_plans cp
  JOIN doctors d ON d.doctor_id = cp.doctor_id
  WHERE cp.patient_id = v_patient_id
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