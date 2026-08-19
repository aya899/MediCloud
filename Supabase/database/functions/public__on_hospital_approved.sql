-- =============================================================================
-- Function: public.on_hospital_approved
-- =============================================================================

CREATE OR REPLACE FUNCTION public.on_hospital_approved()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_patient_phone TEXT;
  v_hospital_name TEXT;
  v_sms_message TEXT;
BEGIN
  SELECT phone_number INTO v_patient_phone
  FROM patients WHERE id = NEW.patient_id;

  SELECT name INTO v_hospital_name
  FROM hospitals WHERE hospital_id = NEW.hospital_id;

  IF NEW.status = 'approved' THEN
    UPDATE patients SET assigned_hospital_id = NEW.hospital_id WHERE id = NEW.patient_id;

    INSERT INTO patient_notifications (patient_id, notification_type, message)
    VALUES (NEW.patient_id, 'hospital_approved',
      'Your request to join ' || v_hospital_name || ' has been approved! You can now select a doctor.');

    --SMS: Notify patient of approval
    v_sms_message := v_hospital_name || ' has Approved your request to join. You can now select a doctor.';

  END IF;

  IF NEW.status = 'rejected' THEN
    INSERT INTO patient_notifications (patient_id, notification_type, message)
    VALUES (NEW.patient_id, 'hospital_rejected',
      'Your request to join ' || v_hospital_name || ' has been declined.');

    -- SMS: Notify patient of rejection
    v_sms_message := v_hospital_name || ' has Rejected your request to join. Please try another hospital.';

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
        'type', 'hospital_decision'
      )
    );
  END IF;

  RETURN NEW;
END;
$function$;