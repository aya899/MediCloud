-- =============================================================================
-- Function: public.add_lab_result
-- =============================================================================

CREATE OR REPLACE FUNCTION public.add_lab_result(p_patient_id uuid, p_test_type_id integer, p_pdf_url text, p_tested_at timestamp with time zone DEFAULT now())
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_hospital_id   TEXT;
  v_hospital_name TEXT;
  v_doctor_id     UUID;
  v_patient_name  TEXT;
  v_test_name     TEXT;
  v_result_id     UUID;
BEGIN
  -- Resolve hospital
  SELECT hospital_id, name
  INTO v_hospital_id, v_hospital_name
  FROM hospitals WHERE auth_id = auth.uid();

  IF v_hospital_id IS NULL THEN
    RETURN json_build_object('success', false, 'error', 'Hospital not found');
  END IF;

  -- Resolve patient + assigned doctor
  SELECT first_name || ' ' || last_name, assigned_doctor_id
  INTO v_patient_name, v_doctor_id
  FROM patients WHERE id = p_patient_id;

  IF v_patient_name IS NULL THEN
    RETURN json_build_object('success', false, 'error', 'Patient not found');
  END IF;

  -- Resolve test name for notification message
  SELECT name INTO v_test_name
  FROM lab_test_types WHERE id = p_test_type_id;

  IF v_test_name IS NULL THEN
    RETURN json_build_object('success', false, 'error', 'Test type not found');
  END IF;

  -- Insert the result record
  INSERT INTO lab_results (
    patient_id, hospital_id, doctor_id,
    test_type_id, pdf_url, tested_at
  ) VALUES (
    p_patient_id, v_hospital_id, v_doctor_id,
    p_test_type_id, p_pdf_url, p_tested_at
  )
  RETURNING id INTO v_result_id;

  -- Notify patient immediately
  INSERT INTO patient_notifications (patient_id, notification_type, message)
  VALUES (
    p_patient_id,
    'lab_result',
    'Your ' || v_test_name || ' result is now available from ' || v_hospital_name || '. You can open and download the PDF from your results screen.'
  );

  -- Notify assigned doctor immediately
  IF v_doctor_id IS NOT NULL THEN
    INSERT INTO doctor_notifications (doctor_id, notification_type, title, message)
    VALUES (
      v_doctor_id,
      'lab_result',
      'New Lab Result — ' || v_patient_name,
      v_test_name || ' result uploaded for ' || v_patient_name || ' by ' || v_hospital_name || '. Open the PDF to review.'
    );
  END IF;

  RETURN json_build_object(
    'success',   true,
    'resultId',  v_result_id,
    'testName',  v_test_name,
    'patient',   v_patient_name,
    'pdfUrl',    p_pdf_url,
    'notified',  json_build_object(
      'patient', true,
      'doctor',  v_doctor_id IS NOT NULL
    ),
    'message', 'Lab result uploaded and notifications sent'
  );
END;
$function$;