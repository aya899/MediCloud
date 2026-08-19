-- =============================================================================
-- Function: public.get_my_device_id
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_my_device_id(p_device_id uuid, p_device_secret text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_device RECORD;
BEGIN
    SELECT device_name, status::text, patient_id, 
           pairing_pin, pin_expires_at, device_secret
    INTO v_device
    FROM wearable_devices
    WHERE device_id = p_device_id;

    IF v_device.device_name IS NULL THEN
        RETURN json_build_object(
            'success', false,
            'error', 'No device registered'
        );
    END IF;

    -- Authenticate via device_secret
    IF v_device.device_secret IS NULL OR v_device.device_secret != p_device_secret THEN
        RETURN json_build_object('success', false, 'error', 'Invalid device credentials');
    END IF;

    -- Still waiting for phone to verify PIN — return current PIN for display
    IF v_device.status = 'offline' THEN
        RETURN json_build_object(
            'success', false,
            'status', 'waiting_for_pairing',
            'pairing_pin', v_device.pairing_pin,
            'pin_expires_at', v_device.pin_expires_at,
            'error', 'Waiting for PIN verification on phone app'
        );
    END IF;

    -- Paired and active
    RETURN json_build_object(
        'success', true,
        'device_id', p_device_id,
        'device_name', v_device.device_name,
        'status', v_device.status,
        'patient_id', v_device.patient_id
    );
END;
$function$;