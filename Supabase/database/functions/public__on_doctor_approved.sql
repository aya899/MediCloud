-- =============================================================================
-- Function: public.on_doctor_approved
-- =============================================================================

CREATE OR REPLACE FUNCTION public.on_doctor_approved()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_patient_phone TEXT;
  v_doctor_name TEXT;
  v_sms_message TEXT;
BEGIN
  SELECT phone_number INTO v_patient_phone
  FROM patients WHERE id = NEW.patient_id;

  SELECT 'Dr. ' || first_name || ' ' || last_name INTO v_doctor_name
  FROM doctors WHERE doctor_id = NEW.doctor_id;

  IF NEW.status = 'approved' THEN
    UPDATE patients SET assigned_doctor_id = NEW.doctor_id WHERE id = NEW.patient_id;

    INSERT INTO patient_notifications (patient_id, notification_type, message)
    VALUES (NEW.patient_id, 'doctor_approved',
      v_doctor_name || ' has accepted your follow-up request!');

    --SMS: Notify patient of approval
    v_sms_message := v_doctor_name || ' has Approved your follow-up request.';

  END IF;

  IF NEW.status = 'rejected' AND OLD.status = 'pending' THEN
    INSERT INTO patient_notifications (patient_id, notification_type, message)
    VALUES (NEW.patient_id, 'doctor_rejected',
      v_doctor_name || ' has declined your request.');

    -- SMS: Notify patient of rejection
    v_sms_message := v_doctor_name || ' has Rejected your follow-up request. Please try another doctor.';

  END IF;

  IF v_patient_phone IS NOT NULL AND v_sms_message IS NOT NULL THEN
    PERFORM net.http_post(
      url := 'https://bbqgvoxvrojhcykbrvcn.supabase.co/functions/v1/send-sms',
      headers := jsonb_build_object(
        'Content-Type', 'application/json',
        'Authorization', 'Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJicWd2b3h2cm9qaGN5a2JydmNuIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc2ODg0NDg5MSwiZXhwIjoyMDg0NDIwODkxfQ.rRHkSND8aHsAApOTTAhoeJa3UZHZRbLIBszk9bF5KI0'
      ),
      body := jsonb_build_object(
        'to', v_patient_phone,
        'message', v_sms_message,
        'type', 'doctor_decision'
      )
    );
  END IF;

  RETURN NEW;
END;
$function$;