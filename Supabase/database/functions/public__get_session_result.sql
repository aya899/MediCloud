-- =============================================================================
-- Function: public.get_session_result
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_session_result(p_session_id uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_result JSON;
BEGIN
    SELECT json_build_object(
        'success', true,
        'session_id', ds.session_id,
        'status', ds.status,
        'started_at', ds.started_at,
        'completed_at', ds.completed_at,
        'overall_severity', ds.overall_severity,
        'probability_score', ds.probability_score,
        'trigger_source', ds.trigger_source,
        'diagnosis', CASE
            WHEN ds.final_diagnosis_id IS NOT NULL THEN
                json_build_object(
                    'diagnosis_id', md.diagnosis_id,
                    'diagnosis_name', md.diagnosis_name,
                    'severity', md.severity,
                    'recommendation', md.recommendation_text
                )
            ELSE NULL
        END,
        'symptoms_reported', (
            SELECT COALESCE(json_agg(json_build_object(
                'question_id', cq.question_id,
                'symptom', cq.statement_text,
                'category', cq.category
            )), '[]'::json)
            FROM session_responses sr
            JOIN chatbot_questions cq ON sr.question_id = cq.question_id
            WHERE sr.session_id = ds.session_id
              AND sr.answer = TRUE
              AND cq.is_gatekeeper = FALSE
              AND cq.statement_text IS NOT NULL
        ),
        'all_responses', (
            SELECT COALESCE(json_agg(json_build_object(
                'question_id', sr.question_id,
                'question_text', cq.question_text,
                'answer', sr.answer
            ) ORDER BY sr.question_id), '[]'::json)
            FROM session_responses sr
            JOIN chatbot_questions cq ON sr.question_id = cq.question_id
            WHERE sr.session_id = ds.session_id
        )
    )
    INTO v_result
    FROM diagnostic_sessions ds
    LEFT JOIN medical_diagnoses md ON ds.final_diagnosis_id = md.diagnosis_id
    WHERE ds.session_id = p_session_id
      AND ds.patient_id = auth.uid();

    IF v_result IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Session not found or unauthorized');
    END IF;

    RETURN v_result;
END;
$function$;