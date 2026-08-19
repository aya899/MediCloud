-- =============================================================================
-- Function: public.get_shared_query_result
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_shared_query_result(p_share_id uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_share        public.shared_query_results%ROWTYPE;
    v_caller_id    UUID;
    v_caller_role  TEXT;
    v_is_recipient BOOLEAN := FALSE;
BEGIN
    v_caller_id := auth.uid();

    IF v_caller_id IS NULL THEN
        RETURN json_build_object(
            'success', FALSE,
            'error',   'unauthorized',
            'message', 'Authentication required.'
        );
    END IF;

    SELECT * INTO v_share
    FROM public.shared_query_results
    WHERE share_id = p_share_id;

    IF NOT FOUND THEN
        RETURN json_build_object(
            'success', FALSE,
            'error',   'not_found',
            'message', 'Shared query result not found.'
        );
    END IF;

    -- Verify the caller is the intended recipient
    IF v_share.recipient_role = 'patient' AND v_share.recipient_id::uuid = v_caller_id THEN
        v_is_recipient := TRUE;
    ELSIF v_share.recipient_role = 'doctor' AND v_share.recipient_id::uuid = v_caller_id THEN
        v_is_recipient := TRUE;
    ELSIF v_share.recipient_role = 'hospital' AND EXISTS (
        SELECT 1 FROM public.hospitals h
        WHERE h.hospital_id = v_share.recipient_id AND h.auth_id = v_caller_id
    ) THEN
        v_is_recipient := TRUE;
    END IF;

    -- Manager can also re-view their own sends
    IF NOT v_is_recipient AND v_share.manager_id = v_caller_id THEN
        v_is_recipient := TRUE;
    END IF;

    IF NOT v_is_recipient THEN
        RETURN json_build_object(
            'success', FALSE,
            'error',   'forbidden',
            'message', 'You are not authorized to view this shared result.'
        );
    END IF;

    -- Mark as read on first access (only for recipients, not the sender)
    IF NOT v_share.is_read AND v_share.manager_id <> v_caller_id THEN
        UPDATE public.shared_query_results
        SET is_read = TRUE, read_at = now()
        WHERE share_id = p_share_id;
    END IF;

    RETURN json_build_object(
        'success',       TRUE,
        'share_id',      v_share.share_id,
        'query_code',    v_share.query_code,
        'query_title',   v_share.query_title,
        'query_payload', v_share.query_payload,
        'parameters',    v_share.parameters,
        'message',       v_share.message,
        'sent_at',       v_share.sent_at,
        'is_read',       v_share.is_read OR (v_share.manager_id <> v_caller_id),
        'read_at',       v_share.read_at
    );
END;
$function$;