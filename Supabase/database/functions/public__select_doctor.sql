-- =============================================================================
-- Function: public.select_doctor
-- =============================================================================

CREATE OR REPLACE FUNCTION public.select_doctor(p_doctor_id uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_patient_id UUID;
  v_patient_name TEXT;
  v_patient_hospital TEXT;
  v_doctor_name TEXT;
  v_doctor_hospital TEXT;
  v_doctor_phone TEXT;
  v_existing_request RECORD;
  v_current_doctor UUID;
  v_request_id UUID;
  v_old_request_id UUID;
  v_old_doctor_name TEXT;
BEGIN
  v_patient_id := auth.uid();

  SELECT first_name || ' ' || last_name, assigned_hospital_id, assigned_doctor_id
  INTO v_patient_name, v_patient_hospital, v_current_doctor
  FROM patients WHERE id = v_patient_id;

  IF v_patient_name IS NULL THEN
    RETURN json_build_object('success', false, 'error', 'Patient not found');
  END IF;

  IF v_patient_hospital IS NULL THEN
    RETURN json_build_object('success', false, 'error', 'You need to join a hospital first before selecting a doctor.');
  END IF;

  IF v_current_doctor = p_doctor_id THEN
    RETURN json_build_object('success', false, 'error', 'You are already assigned to this doctor');
  END IF;

  SELECT first_name || ' ' || last_name, hospital_id, phone_number
  INTO v_doctor_name, v_doctor_hospital, v_doctor_phone
  FROM doctors WHERE doctor_id = p_doctor_id AND status = 'active';

  IF v_doctor_name IS NULL THEN
    RETURN json_build_object('success', false, 'error', 'Doctor not found or not active');
  END IF;

  IF v_patient_hospital != v_doctor_hospital THEN
    RETURN json_build_object('success', false, 'error', 'This doctor belongs to a different hospital.');
  END IF;

  SELECT request_id, status INTO v_existing_request
  FROM doctor_followup_requests
  WHERE patient_id = v_patient_id AND doctor_id = p_doctor_id AND status = 'pending';

  IF v_existing_request.request_id IS NOT NULL THEN
    RETURN json_build_object('success', false, 'error', 'You already have a pending request to this doctor', 'request_id', v_existing_request.request_id);
  END IF;

  SELECT dfr.request_id, d.first_name || ' ' || d.last_name
  INTO v_old_request_id, v_old_doctor_name
  FROM doctor_followup_requests dfr
  JOIN doctors d ON dfr.doctor_id = d.doctor_id
  WHERE dfr.patient_id = v_patient_id AND dfr.status = 'pending';

  IF v_old_request_id IS NOT NULL THEN
    UPDATE doctor_followup_requests
    SET status = 'canceled', reviewed_at = NOW()
    WHERE request_id = v_old_request_id;

    INSERT INTO patient_notifications (patient_id, notification_type, message)
    VALUES (v_patient_id, 'doctor_cancelation',
      'Your request to follow up with Dr. ' || v_old_doctor_name || ' has been cancelled because you submitted a new request to Dr. ' || v_doctor_name || '.');
  END IF;

  INSERT INTO doctor_followup_requests (patient_id, doctor_id, hospital_id, status)
  VALUES (v_patient_id, p_doctor_id, v_patient_hospital, 'pending')
  RETURNING request_id INTO v_request_id;

  INSERT INTO patient_notifications (patient_id, notification_type, message)
  VALUES (v_patient_id, 'doctor_request',
    'Your request to follow up with Dr. ' || v_doctor_name || ' has been submitted.');

  INSERT INTO doctor_notifications (doctor_id, notification_type, title, message, is_read)
  VALUES (p_doctor_id, 'new_patient_request', 'New Patient Request',
    'Patient ' || v_patient_name || ' has requested to follow up with you.', false);

  -- SMS: Notify doctor about new follow-up request
  IF v_doctor_phone IS NOT NULL THEN
    PERFORM net.http_post(
      url := 'https://bbqgvoxvrojhcykbrvcn.supabase.co/functions/v1/send-sms',
      headers := jsonb_build_object(
        'Content-Type', 'application/json',
        'Authorization', 'Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJicWd2b3h2cm9qaGN5a2JydmNuIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc2ODg0NDg5MSwiZXhwIjoyMDg0NDIwODkxfQ.rRHkSND8aHsAApOTTAhoeJa3UZHZRbLIBszk9bF5KI0'
      ),
      body := jsonb_build_object(
        'to', v_doctor_phone,
        'message', 'Patient ' || v_patient_name || ' has requested to follow up with you. Please check your dashboard.',
        'type', 'doctor_followup_request'
      )
    );
  END IF;

  RETURN json_build_object(
    'success', true,
    'message', 'Request submitted successfully',
    'request_id', v_request_id,
    'doctor_name', v_doctor_name,
    'status', 'pending'
  );
END;
$function$;