-- =============================================================================
-- Function: public.validate_share_token
-- =============================================================================

CREATE OR REPLACE FUNCTION public.validate_share_token(p_share_id uuid, p_raw_token text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_caller_id    UUID;
    v_token_hash   TEXT;
    v_token        public.shared_query_tokens%ROWTYPE;
    v_share        public.shared_query_results%ROWTYPE;
    v_is_recipient BOOLEAN := FALSE;
BEGIN
    v_caller_id := auth.uid();

    IF v_caller_id IS NULL THEN
        RETURN json_build_object('success', FALSE, 'error', 'unauthorized',
            'message', 'You must be logged in to view this report.');
    END IF;

    v_token_hash := encode(extensions.digest(p_raw_token, 'sha256'), 'hex');

    SELECT * INTO v_token
    FROM public.shared_query_tokens
    WHERE share_id = p_share_id AND token_hash = v_token_hash;

    IF NOT FOUND THEN
        RETURN json_build_object('success', FALSE, 'error', 'invalid_token',
            'message', 'Invalid or unrecognized token.');
    END IF;

    -- ✦ Expiry is the only time-based gate — no single-use check
    IF v_token.expires_at < now() THEN
        RETURN json_build_object('success', FALSE, 'error', 'token_expired',
            'message', 'This QR code has expired. Please request a new one.');
    END IF;

    SELECT * INTO v_share
    FROM public.shared_query_results WHERE share_id = p_share_id;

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

    IF NOT v_is_recipient THEN
        RETURN json_build_object('success', FALSE, 'error', 'forbidden',
            'message', 'This report was not shared with your account.');
    END IF;

    -- ✦ Removed: used_at UPDATE — token is reusable until expires_at

    RETURN json_build_object(
        'success',  TRUE,
        'share_id', p_share_id,
        'message',  'Token validated. Access granted.'
    );
END;
$function$;