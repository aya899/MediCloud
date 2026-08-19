-- =============================================================================
-- Function: public.regenerate_wearable_pin
-- =============================================================================

CREATE OR REPLACE FUNCTION public.regenerate_wearable_pin(p_device_id uuid, p_device_secret text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_status TEXT;
    v_stored_secret TEXT;
    v_new_pin TEXT;
BEGIN
    SELECT status::text, device_secret
    INTO v_status, v_stored_secret
    FROM wearable_devices
    WHERE device_id = p_device_id;

    IF v_status IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'No device found');
    END IF;

    -- Authenticate via device_secret
    IF v_stored_secret IS NULL OR v_stored_secret != p_device_secret THEN
        RETURN json_build_object('success', false, 'error', 'Invalid device credentials');
    END IF;

    IF v_status = 'online' THEN
        RETURN json_build_object(
            'success', false,
            'error', 'Device already connected. No PIN needed.'
        );
    END IF;

    v_new_pin := LPAD(FLOOR(RANDOM() * 1000000)::TEXT, 6, '0');

    UPDATE wearable_devices
    SET pairing_pin = v_new_pin,
        pin_expires_at = NOW() + INTERVAL '90 seconds'
    WHERE device_id = p_device_id;

    RETURN json_build_object(
        'success', true,
        'device_id', p_device_id,
        'pairing_pin', v_new_pin,
        'expires_in_seconds', 90
    );
END;
$function$;