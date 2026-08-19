-- =============================================================================
-- Function: public.add_care_plan
-- =============================================================================

CREATE OR REPLACE FUNCTION public.add_care_plan(p_patient_id uuid, p_pdf_url text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_doctor_id    UUID;
  v_doctor_name  TEXT;
  v_patient_name TEXT;
  v_plan_id      UUID;
BEGIN
  SELECT doctor_id, first_name || ' ' || last_name
  INTO v_doctor_id, v_doctor_name
  FROM doctors WHERE doctor_id = auth.uid();

  IF v_doctor_id IS NULL THEN
    RETURN json_build_object('success', false, 'error', 'Doctor not found');
  END IF;

  SELECT first_name || ' ' || last_name INTO v_patient_name
  FROM patients
  WHERE id = p_patient_id
    AND assigned_doctor_id = v_doctor_id;

  IF v_patient_name IS NULL THEN
    RETURN json_build_object('success', false, 'error', 'Patient not found or not assigned to you');
  END IF;

  IF p_pdf_url IS NULL OR TRIM(p_pdf_url) = '' THEN
    RETURN json_build_object('success', false, 'error', 'PDF url cannot be empty');
  END IF;

  INSERT INTO care_plans (patient_id, doctor_id, pdf_url)
  VALUES (p_patient_id, v_doctor_id, TRIM(p_pdf_url))
  RETURNING id INTO v_plan_id;

  INSERT INTO patient_notifications (patient_id, notification_type, message)
  VALUES (
    p_patient_id,
    'care_plan',
    ' Dr. ' || v_doctor_name || ' has uploaded a new care plan for you. Open the app to view it.'
  );

  RETURN json_build_object(
    'success',  true,
    'planId',   v_plan_id,
    'patient',  v_patient_name,
    'doctor',   v_doctor_name,
    'pdfUrl',   p_pdf_url,
    'message',  'Care plan uploaded and patient notified'
  );
END;
$function$;