-- =============================================================================
-- Function: public.cancel_chatbot_session
-- =============================================================================

CREATE OR REPLACE FUNCTION public.cancel_chatbot_session(p_session_id uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_patient_id UUID;
    v_status TEXT;
BEGIN
    SELECT ds.patient_id, ds.status
    INTO v_patient_id, v_status
    FROM diagnostic_sessions ds
    WHERE ds.session_id = p_session_id;

    IF v_patient_id IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Session not found');
    END IF;

    IF v_patient_id != auth.uid() THEN
        RETURN json_build_object('success', false, 'error', 'Unauthorized');
    END IF;

    IF v_status NOT IN ('in_progress','awaiting_ai') THEN
        RETURN json_build_object('success', false, 'error', 'Cannot cancel session with status ' || v_status);
    END IF;

    UPDATE diagnostic_sessions
    SET status = 'cancelled', 
        completed_at = NOW()
    WHERE session_id = p_session_id;

    RETURN json_build_object('success', true, 'message', 'Session cancelled');
END;
$function$;