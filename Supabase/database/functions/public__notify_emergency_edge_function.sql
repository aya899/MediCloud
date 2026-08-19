-- =============================================================================
-- Function: public.notify_emergency_edge_function
-- =============================================================================

CREATE OR REPLACE FUNCTION public.notify_emergency_edge_function()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_severity TEXT;
BEGIN
    IF NEW.status != 'emergency_stop' THEN
        RETURN NEW;
    END IF;
    -- get the severity level
    SELECT severity INTO v_severity 
    FROM medical_diagnoses 
    WHERE diagnosis_id = NEW.final_diagnosis_id;

    -- if the situation is critical or high, we send a signal to the Edge Function
    IF v_severity IN ('critical', 'high') THEN
        PERFORM net.http_post(
            url := 'https://bbqgvoxvrojhcykbrvcn.supabase.co/functions/v1/chatbot-emergency-alert', 
            headers := jsonb_build_object(
                'Content-Type', 'application/json',
                'Authorization', 'Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJicWd2b3h2cm9qaGN5a2JydmNuIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc2ODg0NDg5MSwiZXhwIjoyMDg0NDIwODkxfQ.rRHkSND8aHsAApOTTAhoeJa3UZHZRbLIBszk9bF5KI0'
            ),
            body := jsonb_build_object(
                'session_id', NEW.session_id,
                'patient_id', NEW.patient_id,
                'severity', v_severity
            )
        );
    END IF;
    RETURN NEW;
END;
$function$;