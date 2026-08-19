-- =============================================================================
-- Function: public.regenerate_wearable_pin
-- =============================================================================

CREATE OR REPLACE FUNCTION public.regenerate_wearable_pin()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_device_id UUID;
    v_status TEXT;
    v_new_pin TEXT;
BEGIN
    SELECT device_id, status::text
    INTO v_device_id, v_status
    FROM wearable_devices
    WHERE patient_id = auth.uid()
    ORDER BY created_at DESC
    LIMIT 1;

    IF v_device_id IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'No device found');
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
        pin_expires_at = NOW() + INTERVAL '10 minutes'
    WHERE device_id = v_device_id;

    RETURN json_build_object(
        'success', true,
        'device_id', v_device_id,
        'pairing_pin', v_new_pin,
        'expires_in_minutes', 10
    );
END;
$function$;