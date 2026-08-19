-- =============================================================================
-- Function: public.cancel_doctor_medical_report_request
-- =============================================================================

CREATE OR REPLACE FUNCTION public.cancel_doctor_medical_report_request(p_request_id integer)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
  v_doctor_id   UUID;
  v_doctor_name TEXT;
  v_patient_name TEXT;  
  v_request     medical_report_requests%ROWTYPE;
BEGIN
  v_doctor_id := auth.uid();

  SELECT first_name || ' ' || last_name
  INTO v_doctor_name
  FROM doctors WHERE doctor_id = v_doctor_id;

  IF v_doctor_name IS NULL THEN
    RETURN json_build_object('error', 'Only doctors can cancel requests');
  END IF;

  SELECT * INTO v_request
  FROM medical_report_requests WHERE request_id = p_request_id;

  IF NOT FOUND THEN
    RETURN json_build_object('error', 'Request not found');
  END IF;

  IF v_request.doctor_id != v_doctor_id THEN
    RETURN json_build_object('error', 'This request does not belong to you');
  END IF;

  IF v_request.status != 'pending' THEN
    RETURN json_build_object(
      'error', 'Only pending requests can be cancelled. Current status: ' || v_request.status::TEXT
    );
  END IF;

  -- get patient name 
  SELECT first_name || ' ' || last_name
  INTO v_patient_name
  FROM patients WHERE id = v_request.patient_id;

  UPDATE medical_report_requests
  SET status = 'cancelled', completion_date = NOW()
  WHERE request_id = p_request_id;

  -- Notify hospital
  INSERT INTO hospital_notifications (hospital_id, notification_type, title, message)
  VALUES (
    v_request.hospital_id,
    'medical_report_cancelled',
    'Medical Report Request Cancelled',
    v_doctor_name || ' has cancelled the medical report request for patient ' || COALESCE(v_patient_name, 'Unknown') || '.'
  );

  -- Notify patient
  INSERT INTO patient_notifications (patient_id, notification_type, message)
  VALUES (
    v_request.patient_id,
    'medical_report_cancelled',
    'Dr. ' || v_doctor_name || ' has cancelled the medical report request.'
  );

  RETURN json_build_object(
    'success',   true,
    'requestId', p_request_id,
    'status',    'cancelled',
    'message',   'Request cancelled successfully'
  );
END;
$function$;