-- =============================================================================
-- Function: public.select_hospital
-- =============================================================================

CREATE OR REPLACE FUNCTION public.select_hospital(p_hospital_id text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_patient_id UUID;
  v_patient_name TEXT;
  v_hospital_name TEXT;
  v_hospital_phone TEXT;
  v_existing_request RECORD;
  v_current_hospital TEXT;
  v_request_id UUID;
  v_old_hospital_name TEXT;
  v_old_request_id UUID;
  v_old_hospital_id TEXT;
BEGIN
  v_patient_id = auth.uid();

  SELECT first_name || ' ' || last_name, assigned_hospital_id
  INTO v_patient_name, v_current_hospital
  FROM patients WHERE id = v_patient_id;

  IF v_patient_name IS NULL THEN
    RETURN json_build_object('success', false, 'error', 'Patient not found');
  END IF;

  SELECT name, phone INTO v_hospital_name, v_hospital_phone
  FROM hospitals WHERE hospital_id = p_hospital_id;

  IF v_hospital_name IS NULL THEN
    RETURN json_build_object('success', false, 'error', 'Hospital not found');
  END IF;

  IF v_current_hospital = p_hospital_id THEN
    RETURN json_build_object('success', false, 'error', 'You are already assigned to this hospital');
  END IF;

  SELECT request_id, status INTO v_existing_request
  FROM hospital_join_requests
  WHERE patient_id = v_patient_id AND hospital_id = p_hospital_id AND status = 'pending';

  IF v_existing_request.request_id IS NOT NULL THEN
    RETURN json_build_object('success', false, 'error', 'You have a pending request to this hospital', 'request_id', v_existing_request.request_id);
  END IF;

  SELECT jr.request_id, jr.hospital_id, h.name
  INTO v_old_request_id, v_old_hospital_id, v_old_hospital_name
  FROM hospital_join_requests jr
  JOIN hospitals h ON jr.hospital_id = h.hospital_id
  WHERE jr.patient_id = v_patient_id AND jr.status = 'pending';

  IF v_old_request_id IS NOT NULL THEN
    UPDATE hospital_join_requests
    SET status = 'canceled', reviewed_at = NOW()
    WHERE request_id = v_old_request_id;

    INSERT INTO patient_notifications(patient_id, notification_type, message)
    VALUES(v_patient_id, 'hospital_cancelation',
      'Your request to join ' || v_old_hospital_name || ' has been cancelled because you submitted a new request to ' || v_hospital_name || '.');

    INSERT INTO hospital_notifications(hospital_id, notification_type, title, message)
    VALUES(v_old_hospital_id, 'join_request_cancelled', 'Join Request Cancelled',
      'Patient ' || v_patient_name || ' has cancelled their join request (switched to another hospital).');
  END IF;

  INSERT INTO hospital_join_requests(patient_id, hospital_id, status)
  VALUES(v_patient_id, p_hospital_id, 'pending')
  RETURNING request_id INTO v_request_id;

  INSERT INTO patient_notifications(patient_id, notification_type, message)
  VALUES(v_patient_id, 'hospital_request',
    'Your request to join ' || v_hospital_name || ' has been submitted. You will be notified once the hospital reviews your request.');

  INSERT INTO hospital_notifications(hospital_id, notification_type, title, message)
  VALUES(p_hospital_id, 'join_request', 'New Join Request',
    'Patient ' || v_patient_name || ' has requested to join your hospital.');

  -- SMS: Notify hospital about new join request
  IF v_hospital_phone IS NOT NULL THEN
    PERFORM net.http_post(
      url := 'https://bbqgvoxvrojhcykbrvcn.supabase.co/functions/v1/send-sms',
      headers := jsonb_build_object(
        'Content-Type', 'application/json',
        'Authorization', 'Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJicWd2b3h2cm9qaGN5a2JydmNuIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc2ODg0NDg5MSwiZXhwIjoyMDg0NDIwODkxfQ.rRHkSND8aHsAApOTTAhoeJa3UZHZRbLIBszk9bF5KI0'
      ),
      body := jsonb_build_object(
        'to', v_hospital_phone,
        'message', 'Patient ' || v_patient_name || ' has requested to join your hospital. Please check your dashboard.',
        'type', 'hospital_join_request'
      )
    );
  END IF;

  RETURN json_build_object(
    'success', true,
    'message', 'Request submitted successfully',
    'request_id', v_request_id,
    'hospital_name', v_hospital_name,
    'status', 'pending'
  );
END;
$function$;