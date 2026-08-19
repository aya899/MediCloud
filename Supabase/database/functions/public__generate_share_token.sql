-- =============================================================================
-- Function: public.generate_share_token
-- =============================================================================

CREATE OR REPLACE FUNCTION public.generate_share_token(p_share_id uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_raw_token  TEXT;
    v_token_hash TEXT;
    v_share      public.shared_query_results%ROWTYPE;
    v_is_manager BOOLEAN;
    v_is_recipient BOOLEAN;
BEGIN
    -- ✦ Fetch the share record
    SELECT * INTO v_share
    FROM public.shared_query_results
    WHERE share_id = p_share_id;

    IF NOT FOUND THEN
        RETURN json_build_object('success', FALSE, 'error', 'not_found',
            'message', 'Share record not found.');
    END IF;

    v_is_manager   := public.is_manager() AND v_share.manager_id = auth.uid();
    v_is_recipient := v_share.recipient_id::uuid = auth.uid();

    -- ✦ Must be either the owning manager or the intended recipient
    IF NOT (v_is_manager OR v_is_recipient) THEN
        RETURN json_build_object('success', FALSE, 'error', 'unauthorized',
            'message', 'Only the report manager or intended recipient can generate a token.');
    END IF;

    -- ✦ One-time guard per role — manager and recipient each get one attempt
    IF EXISTS (
        SELECT 1 FROM public.shared_query_tokens
        WHERE share_id = p_share_id
          AND generated_by = CASE WHEN v_is_manager THEN 'manager' ELSE 'recipient' END
    ) THEN
        RETURN json_build_object('success', FALSE, 'error', 'already_generated',
            'message', 'A token has already been generated for this role on this report.');
    END IF;

    -- ✦ Generate token
    v_raw_token  := encode(extensions.gen_random_bytes(32), 'hex');
    v_token_hash := encode(extensions.digest(v_raw_token, 'sha256'), 'hex');

    INSERT INTO public.shared_query_tokens (share_id, token_hash, generated_by, created_at, expires_at)
    VALUES (
        p_share_id,
        v_token_hash,
        CASE WHEN v_is_manager THEN 'manager' ELSE 'recipient' END,  -- ✦ track who generated
        now(),
        now() + INTERVAL '30 minutes'
    );

    RETURN json_build_object(
        'success',     TRUE,
        'share_id',    p_share_id,
        'raw_token',   v_raw_token,
        'generated_by', CASE WHEN v_is_manager THEN 'manager' ELSE 'recipient' END,
        'expires_at',  (now() + INTERVAL '30 minutes')
    );
END;
$function$;