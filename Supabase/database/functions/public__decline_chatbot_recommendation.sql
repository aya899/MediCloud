-- =============================================================================
-- Function: public.decline_chatbot_recommendation
-- =============================================================================

CREATE OR REPLACE FUNCTION public.decline_chatbot_recommendation(p_reading_id bigint)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_patient_id UUID;
    v_patient_name TEXT;
    v_doctor_id UUID;
    v_hospital_id TEXT;
    v_reading RECORD;
    v_session_id UUID;
    v_already_declined BOOLEAN;
    v_trigger_source TEXT;
BEGIN
    v_patient_id := auth.uid();

    -- Verify reading belongs to patient
    SELECT r.id, r.heart_rate, r.blood_oxygen, r.reading_status
    INTO v_reading
    FROM heart_health_readings r
    WHERE r.id = p_reading_id
      AND r.patient_id = v_patient_id;

    IF v_reading.id IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Reading not found');
    END IF;

    --  Only allow declining for abnormal readings
    IF v_reading.reading_status NOT IN ('warning', 'critical') THEN
        RETURN json_build_object(
            'success', false, 
            'error', 'No symptom assessment was recommended for this reading'
        );
    END IF;

    -- Check if already declined (prevent duplicate notifications)
    SELECT EXISTS (
        SELECT 1 FROM patient_notifications
        WHERE patient_id = v_patient_id
          AND notification_type = 'chatbot_declined'
          AND message LIKE '%HR: ' || v_reading.heart_rate || '%'
          AND created_at > NOW() - INTERVAL '1 hour'
    ) INTO v_already_declined;

    IF v_already_declined THEN
        RETURN json_build_object(
            'success', false, 
            'error', 'You have already declined the assessment for this reading'
        );
    END IF;

    -- Get patient info
    SELECT p.first_name || ' ' || p.last_name, 
           p.assigned_doctor_id,
           p.assigned_hospital_id
    INTO v_patient_name, v_doctor_id, v_hospital_id
    FROM patients p
    WHERE p.id = v_patient_id;

    -- Cancel the dangling diagnostic session
    SELECT ds.session_id INTO v_session_id
    FROM diagnostic_sessions ds
    WHERE ds.trigger_reading_id = p_reading_id
      AND ds.patient_id = v_patient_id
      AND ds.status IN ('in_progress', 'awaiting_ai');

    IF v_reading.reading_status = 'critical' THEN
        v_trigger_source := 'wearable_critical';
    ELSE
        v_trigger_source := 'wearable_warning';
    END IF;

    --for doctor dashboard
    IF v_session_id IS NOT NULL THEN
      UPDATE diagnostic_sessions
      SET status       = 'cancelled',
        completed_at = NOW()
      WHERE session_id = v_session_id;
    ELSE

      INSERT INTO diagnostic_sessions (
        patient_id, 
        trigger_reading_id, 
        status, 
        started_at, 
        completed_at, 
        trigger_source
      )
      VALUES (
        v_patient_id, 
        p_reading_id, 
        'cancelled', 
        NOW(), 
        NOW(), 
        v_trigger_source
      );
    END IF;


    -- Notify doctor that patient declined
    IF v_doctor_id IS NOT NULL THEN
        BEGIN
            INSERT INTO doctor_notifications (doctor_id, notification_type, title, message)
            VALUES (
                v_doctor_id,
                'chatbot_declined',
                'Patient Declined Symptom Assessment',
                'Patient ' || COALESCE(v_patient_name, 'Unknown') || 
                ' declined the symptom assessment after abnormal readings (HR: ' ||
                v_reading.heart_rate || ', SpO2: ' || 
                COALESCE(v_reading.blood_oxygen::text, 'N/A') ||
                '). Consider reaching out or making a decision based on vitals alone.'
            );
        EXCEPTION WHEN OTHERS THEN NULL;
        END;
    END IF;
    -- Notify patient
    BEGIN
        INSERT INTO patient_notifications (patient_id, notification_type, message)
        VALUES (
            v_patient_id,
            'chatbot_declined',
            'You declined the symptom assessment. Your doctor has been notified and will review your readings.'
        );
    EXCEPTION WHEN OTHERS THEN NULL;
    END;

    RETURN json_build_object(
        'success', true,
        'message', 'Your doctor has been notified',
        'session_cancelled', true
    );
END;
$function$;