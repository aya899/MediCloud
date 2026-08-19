-- =============================================================================
-- Function: public.request_medical_report_by_doctor
-- =============================================================================

CREATE OR REPLACE FUNCTION public.request_medical_report_by_doctor(p_patient_id uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_doctor_id       UUID;
  v_doctor_name     TEXT;
  v_doctor_hospital TEXT;
  v_hospital_name   TEXT;
  v_patient_name    TEXT;  
  v_request_id      INT;
BEGIN
  v_doctor_id := auth.uid();

  SELECT first_name || ' ' || last_name, hospital_id
  INTO v_doctor_name, v_doctor_hospital
  FROM doctors WHERE doctor_id = v_doctor_id;

  IF v_doctor_name IS NULL THEN
    RETURN json_build_object('success', false, 'error', 'Only doctors can use this function');
  END IF;

  IF v_doctor_hospital IS NULL THEN
    RETURN json_build_object('success', false, 'error', 'You are not assigned to any hospital');
  END IF;

  SELECT name INTO v_hospital_name
  FROM hospitals WHERE hospital_id = v_doctor_hospital;

  -- get patient name
  SELECT first_name || ' ' || last_name
  INTO v_patient_name
  FROM patients WHERE id = p_patient_id;

  IF NOT EXISTS (
    SELECT 1 FROM patients
    WHERE id = p_patient_id
      AND assigned_doctor_id = v_doctor_id
  ) THEN
    RETURN json_build_object(
      'success', false,
      'error',   'You can only request reports for your assigned patients'
    );
  END IF;

  IF EXISTS (
    SELECT 1 FROM medical_report_requests
    WHERE doctor_id      = v_doctor_id
      AND patient_id     = p_patient_id
      AND hospital_id    = v_doctor_hospital
      AND requester_type = 'doctor'
      AND status         = 'pending'
  ) THEN
    RETURN json_build_object('success', false, 'error', 'A pending request already exists for this patient');
  END IF;

  INSERT INTO medical_report_requests (doctor_id, patient_id, hospital_id, status, requester_type)
  VALUES (v_doctor_id, p_patient_id, v_doctor_hospital, 'pending', 'doctor')
  RETURNING request_id INTO v_request_id;

  --  Notify hospital 
  INSERT INTO hospital_notifications (hospital_id, notification_type, title, message)
  VALUES (
    v_doctor_hospital,
    'medical_report_request',
    'New Medical Report Request',
    v_doctor_name || ' has requested a medical report for patient ' || COALESCE(v_patient_name, 'Unknown') || '.'
  );

  -- Notify patient
  INSERT INTO patient_notifications (patient_id, notification_type, message)
  VALUES (
    p_patient_id,
    'medical_report_request',
    'Dr. ' || v_doctor_name || ' has requested your medical report from ' || v_hospital_name || '.'
  );

  RETURN json_build_object(
    'success',       true,
    'request_id',    v_request_id,
    'hospital_id',   v_doctor_hospital,
    'hospital_name', v_hospital_name,
    'status',        'pending',
    'requester',     'doctor'
  );
END;
$function$;