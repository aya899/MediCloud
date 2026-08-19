-- =============================================================================
-- Function: public.get_pairing_block_status
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_pairing_block_status()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_patient_id UUID;
    v_failed_attempts INT;
    v_last_failed_at TIMESTAMPTZ;
    v_block_window_minutes INT := 30;
    v_max_attempts INT := 3;
    v_seconds_remaining INT;
BEGIN
    v_patient_id := auth.uid();

    IF v_patient_id IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Authentication required');
    END IF;

    SELECT COUNT(*), MAX(attempted_at)
    INTO v_failed_attempts, v_last_failed_at
    FROM wearable_pairing_attempts
    WHERE patient_id = v_patient_id
      AND was_successful = false
      AND attempted_at > NOW() - (v_block_window_minutes || ' minutes')::INTERVAL;

    IF v_failed_attempts >= v_max_attempts THEN
        v_seconds_remaining := GREATEST(EXTRACT(EPOCH FROM (
            v_last_failed_at + (v_block_window_minutes || ' minutes')::INTERVAL - NOW()
        ))::INT, 0);

        RETURN json_build_object(
            'success', true,
            'is_blocked', true,
            'failed_attempts', v_failed_attempts,
            'unlock_in_seconds', v_seconds_remaining,
            'unlock_at', v_last_failed_at + (v_block_window_minutes || ' minutes')::INTERVAL,
            'message', format(
                'Pairing locked. Try again in %s minutes.',
                CEIL(v_seconds_remaining / 60.0)::INT
            )
        );
    END IF;

    RETURN json_build_object(
        'success', true,
        'is_blocked', false,
        'failed_attempts', v_failed_attempts,
        'attempts_remaining', v_max_attempts - v_failed_attempts
    );
END;
$function$;