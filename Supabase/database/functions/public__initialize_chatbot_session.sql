-- =============================================================================
-- Function: public.initialize_chatbot_session
-- =============================================================================

CREATE OR REPLACE FUNCTION public.initialize_chatbot_session(p_trigger_source text DEFAULT 'manual'::text, p_trigger_reading_id bigint DEFAULT NULL::bigint)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_patient_id UUID;
    v_session_id UUID;
    v_last_question_id INT;
    v_last_answer BOOLEAN;
    v_next_question_id INT;
    v_existing_session_id UUID;
    v_existing_status TEXT;
    v_first_question JSON;
    v_symptoms_text TEXT;
BEGIN
    SELECT id INTO v_patient_id
    FROM patients
    WHERE id = auth.uid();

    IF v_patient_id IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Patient not found');
    END IF;

    -- Check for existing active session (within 24 hours)
    SELECT ds.session_id, ds.status
    INTO v_existing_session_id, v_existing_status
    FROM diagnostic_sessions ds
    WHERE ds.patient_id = v_patient_id
      AND ds.status IN ('in_progress', 'awaiting_ai')
      AND ds.started_at > NOW() - INTERVAL '24 hours'
    ORDER BY ds.started_at DESC
    LIMIT 1;

    -- If session is already awaiting_ai, tell Flutter to call Edge Function
    IF v_existing_session_id IS NOT NULL AND v_existing_status = 'awaiting_ai' THEN
        RETURN json_build_object(
            'success', true,
            'session_id', v_existing_session_id,
            'is_resume', true,
            'status', 'awaiting_ai',
            'message', 'Session is waiting for AI risk assessment. Call the ai-diagnosis endpoint.'
        );
    END IF;

    -- Resume existing in_progress session
    IF v_existing_session_id IS NOT NULL THEN

        -- Find the last answered question
        SELECT sr.question_id, sr.answer
        INTO v_last_question_id, v_last_answer
        FROM session_responses sr
        WHERE sr.session_id = v_existing_session_id
        ORDER BY sr.created_at DESC
        LIMIT 1;

        IF v_last_question_id IS NOT NULL THEN
            -- Figure out what the next question should be
            SELECT CASE WHEN v_last_answer THEN cq.if_yes_next_id ELSE cq.if_no_next_id END
            INTO v_next_question_id
            FROM chatbot_questions cq
            WHERE cq.question_id = v_last_question_id;

            IF v_next_question_id IS NOT NULL THEN
                -- There IS a next question → return it
                SELECT row_to_json(q) INTO v_first_question
                FROM (
                    SELECT question_id, question_text, category, is_gatekeeper
                    FROM chatbot_questions
                    WHERE question_id = v_next_question_id
                ) q;

                RETURN json_build_object(
                    'success', true,
                    'session_id', v_existing_session_id,
                    'is_resume', true,
                    'trigger_source', p_trigger_source,
                    'next_question', v_first_question
                );
            ELSE
                -- No next question — questions are done
                -- Build symptoms summary and transition to awaiting_ai
                SELECT string_agg(cq.statement_text, '; ')
                INTO v_symptoms_text
                FROM session_responses sr
                JOIN chatbot_questions cq ON sr.question_id = cq.question_id
                WHERE sr.session_id = v_existing_session_id
                  AND sr.answer = TRUE
                  AND cq.is_gatekeeper = FALSE
                  AND cq.statement_text IS NOT NULL;

                UPDATE diagnostic_sessions
                SET status = 'awaiting_ai',
                    symptoms_summary = v_symptoms_text
                WHERE session_id = v_existing_session_id;

                RETURN json_build_object(
                    'success', true,
                    'session_id', v_existing_session_id,
                    'is_resume', true,
                    'status', 'awaiting_ai',
                    'message', 'Session questions complete. Call the ai-diagnosis endpoint.'
                );
            END IF;
        ELSE
            -- Session exists but no answers yet → start from Q1
            SELECT row_to_json(q) INTO v_first_question
            FROM (
                SELECT question_id, question_text, category, is_gatekeeper
                FROM chatbot_questions
                WHERE question_id = 1
            ) q;

            RETURN json_build_object(
                'success', true,
                'session_id', v_existing_session_id,
                'is_resume', true,
                'trigger_source', p_trigger_source,
                'next_question', v_first_question
            );
        END IF;
    END IF;

    -- Cancel old stale sessions (older than 24 hours)
    UPDATE diagnostic_sessions
    SET status = 'cancelled', completed_at = NOW()
    WHERE patient_id = v_patient_id
      AND status IN ('in_progress', 'awaiting_ai')
      AND started_at <= NOW() - INTERVAL '24 hours';

    -- Create new session
    INSERT INTO diagnostic_sessions (
        patient_id, status, trigger_source, trigger_reading_id
    )
    VALUES (
        v_patient_id, 'in_progress', p_trigger_source, p_trigger_reading_id
    )
    RETURNING session_id INTO v_session_id;

    SELECT row_to_json(q) INTO v_first_question
    FROM (
        SELECT question_id, question_text, category, is_gatekeeper
        FROM chatbot_questions
        WHERE question_id = 1
    ) q;

    -- Notify if auto-triggered by wearable
    IF p_trigger_source IN ('wearable_warning', 'wearable_critical') THEN
        INSERT INTO patient_notifications (patient_id, notification_type, message)
        VALUES (
            v_patient_id,
            'chatbot_auto_trigger',
            CASE
                WHEN p_trigger_source = 'wearable_critical' THEN
                    'Your wearable detected a CRITICAL reading. A symptom assessment has been started automatically.'
                ELSE
                    'Your wearable detected abnormal readings. We recommend completing a quick symptom assessment.'
            END
        );
    END IF;

    RETURN json_build_object(
        'success', true,
        'session_id', v_session_id,
        'is_resume', false,
        'trigger_source', p_trigger_source,
        'next_question', v_first_question
    );
END;
$function$;