-- =============================================================================
-- Function: public.handle_chatbot_answer
-- =============================================================================

CREATE OR REPLACE FUNCTION public.handle_chatbot_answer(p_session_id uuid, p_question_id integer, p_answer boolean)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_patient_id        UUID;
    v_session_status    TEXT;
    v_next_id           INT;
    v_diag_id           INT;
    v_category          TEXT;
    v_is_gatekeeper     BOOLEAN;
    v_diagnosis         RECORD;
    v_symptom_count     INT;
    v_symptoms_text     TEXT;
BEGIN
    -- VALIDATION
    SELECT ds.patient_id, ds.status
    INTO v_patient_id, v_session_status
    FROM diagnostic_sessions ds
    WHERE ds.session_id = p_session_id;

    IF v_patient_id IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Session not found');
    END IF;

    IF v_patient_id != auth.uid() THEN
        RETURN json_build_object('success', false, 'error', 'Unauthorized');
    END IF;

    IF v_session_status != 'in_progress' THEN
        RETURN json_build_object(
            'success', false,
            'error', 'Session is not active. Current status: ' || v_session_status
        );
    END IF;

    -- Get question details
    SELECT
        CASE WHEN p_answer THEN cq.if_yes_next_id ELSE cq.if_no_next_id END,
        cq.trigger_diagnosis_id,
        cq.category,
        cq.is_gatekeeper
    INTO v_next_id, v_diag_id, v_category, v_is_gatekeeper
    FROM chatbot_questions cq
    WHERE cq.question_id = p_question_id;

    IF v_category IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Invalid question');
    END IF;

    -- Check if already answered
    IF EXISTS (
        SELECT 1 FROM session_responses
        WHERE session_id = p_session_id AND question_id = p_question_id
    ) THEN
        RETURN json_build_object(
            'success', false,
            'error', 'This question has already been answered in this session'
        );
    END IF;

    -- Save the answer
    INSERT INTO session_responses (session_id, question_id, answer)
    VALUES (p_session_id, p_question_id, p_answer);

    -- PATH 1: EMERGENCY RED FLAGS ONLY
    -- YES + trigger + no next + emergency_red_flags category
    -- Chatbot handles this directly — NO AI call needed
    IF p_answer = TRUE 
       AND v_diag_id IS NOT NULL 
       AND v_next_id IS NULL 
       AND v_category = 'emergency_red_flags' THEN

        SELECT diagnosis_id, diagnosis_name, severity, recommendation_text
        INTO v_diagnosis
        FROM medical_diagnoses
        WHERE diagnosis_id = v_diag_id;

        -- Build symptoms summary
        SELECT string_agg(cq.statement_text, '; ')
        INTO v_symptoms_text
        FROM session_responses sr
        JOIN chatbot_questions cq ON sr.question_id = cq.question_id
        WHERE sr.session_id = p_session_id
          AND sr.answer = TRUE
          AND cq.is_gatekeeper = FALSE
          AND cq.statement_text IS NOT NULL;

        -- Set final diagnosis — chatbot has authority for emergencies
        UPDATE diagnostic_sessions
        SET status = 'emergency_stop',
            final_diagnosis_id = v_diagnosis.diagnosis_id,
            overall_severity = v_diagnosis.severity,
            symptoms_summary = v_symptoms_text,
            completed_at = NOW()
        WHERE session_id = p_session_id;

        -- Create emergency alert (triggers notify_on_emergency_alert for doctor)
        INSERT INTO emergency_alerts (
            patient_id, alert_type, severity,
            trigger_value, message, is_acknowledged
        ) VALUES (
            v_patient_id, 'chatbot_emergency', 'critical',
            jsonb_build_object('session_id', p_session_id, 'question_id', p_question_id),
            'EMERGENCY: ' || v_diagnosis.diagnosis_name || '. ' || v_diagnosis.recommendation_text,
            false
        );

        -- Patient notification
        INSERT INTO patient_notifications (patient_id, notification_type, message)
        VALUES (v_patient_id, 'emergency_diagnosis',
                'EMERGENCY: ' || v_diagnosis.diagnosis_name || '. ' || v_diagnosis.recommendation_text);

        RETURN json_build_object(
            'success', true,
            'status', 'emergency_stop',
            'is_emergency', true,
            'session_id', p_session_id,
            'diagnosis', json_build_object(
                'diagnosis_id', v_diagnosis.diagnosis_id,
                'diagnosis_name', v_diagnosis.diagnosis_name,
                'severity', v_diagnosis.severity,
                'recommendation', v_diagnosis.recommendation_text
            )
        );
    END IF;

    -- HAS NEXT QUESTION → continue chatbot
    IF v_next_id IS NOT NULL THEN
        RETURN json_build_object(
            'success', true,
            'status', 'next_question',
            'session_id', p_session_id,
            'next_question', (
                SELECT row_to_json(q) FROM (
                    SELECT question_id, question_text, category, is_gatekeeper
                    FROM chatbot_questions WHERE question_id = v_next_id
                ) q
            )
        );
    END IF;

    -- PATH 3: END OF QUESTIONS → send to AI
    -- Chatbot does NOT make diagnosis here anymore
    -- Just transitions to awaiting_ai with symptoms summary

    -- Build symptoms summary for the AI and for display
    SELECT string_agg(cq.statement_text, '; ')
    INTO v_symptoms_text
    FROM session_responses sr
    JOIN chatbot_questions cq ON sr.question_id = cq.question_id
    WHERE sr.session_id = p_session_id
      AND sr.answer = TRUE
      AND cq.is_gatekeeper = FALSE
      AND cq.statement_text IS NOT NULL;

    -- Count symptoms for informational purposes
    SELECT COUNT(*) INTO v_symptom_count
    FROM session_responses sr
    JOIN chatbot_questions cq ON sr.question_id = cq.question_id
    WHERE sr.session_id = p_session_id
      AND sr.answer = TRUE
      AND cq.is_gatekeeper = FALSE;


    UPDATE diagnostic_sessions
    SET status = 'awaiting_ai',
        symptoms_summary = v_symptoms_text
    WHERE session_id = p_session_id;

    RETURN json_build_object(
        'success', true,
        'status', 'awaiting_ai',
        'is_emergency', false,
        'session_id', p_session_id,
        'symptom_count', v_symptom_count,
        'message', 'Assessment complete. Analyzing your responses with AI...'
    );
END;
$function$;