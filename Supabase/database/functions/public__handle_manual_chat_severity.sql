-- =============================================================================
-- Function: public.handle_manual_chat_severity
-- =============================================================================

CREATE OR REPLACE FUNCTION public.handle_manual_chat_severity()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_patient_id UUID;
    v_doctor_id UUID;
    v_doctor_name TEXT;
    v_patient_name TEXT;
    v_patient_msg TEXT;
    v_service_key  TEXT;
BEGIN
    -- Only trigger for Manual sessions with Critical or High severity
    IF (NEW.overall_severity IN ('critical', 'high') AND NEW.trigger_source = 'manual') THEN

        -- Fetch Names and IDs (NULL-safe doctor name in case no doctor is assigned)
        SELECT p.id, p.assigned_doctor_id,
               COALESCE(d.first_name || ' ' || d.last_name, 'your assigned doctor'),
               (p.first_name || ' ' || p.last_name)
        INTO v_patient_id, v_doctor_id, v_doctor_name, v_patient_name
        FROM patients p
        LEFT JOIN doctors d ON p.assigned_doctor_id = d.doctor_id
        WHERE p.id = NEW.patient_id;

        -- Prepare Patient Message based on Severity
        IF (NEW.overall_severity = 'critical') THEN
            v_patient_msg := format('Urgent: AI detected critical risk. We have notified Dr. %s and your relatives. Please stay calm and follow the upcoming medical advice.', v_doctor_name);

            -- Notify Doctor ONLY if Critical
            IF v_doctor_id IS NOT NULL THEN
                INSERT INTO public.doctor_notifications (doctor_id, notification_type, title, message)
                VALUES (
                    v_doctor_id,
                    'critical_manual_alert',
                    'CRITICAL: Immediate Review Required',
                    format('Patient %s is in critical condition. Open your dashboard now to review this session and provide instructions.', v_patient_name)
                );
            END IF;
        ELSE
            -- Message for HIGH severity (No doctor notification)
            v_patient_msg := 'High Risk Detected: We have notified your relatives about your status. Please consider consulting your doctor soon for a follow-up.';
        END IF;

        -- Insert into Patient Notifications table
        INSERT INTO public.patient_notifications (patient_id, notification_type, message)
        VALUES (v_patient_id, 'assessment_result', v_patient_msg);

        v_service_key := public.get_service_role_key();

        -- Call Edge Function for SMS (Relative)
        IF v_service_key IS NOT NULL THEN
        PERFORM net.http_post(
            url := 'https://bbqgvoxvrojhcykbrvcn.supabase.co/functions/v1/chatbot-emergency-alert',
            headers := jsonb_build_object(
                'Content-Type', 'application/json',
                'Authorization', 'Bearer ' || v_service_key
            ),
            body := jsonb_build_object(
                'trigger_type', 'chat_completed_alert',
                'patient_id', v_patient_id,
                'severity', NEW.overall_severity,
                'session_id', NEW.session_id,
                'doctor_name', v_doctor_name
            )
        );
        END IF;
    END IF;
    RETURN NEW;
END;
$function$;