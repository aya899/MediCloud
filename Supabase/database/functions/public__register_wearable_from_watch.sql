-- =============================================================================
-- Function: public.register_wearable_from_watch
-- =============================================================================

CREATE OR REPLACE FUNCTION public.register_wearable_from_watch(p_device_name text, p_manufacturer text DEFAULT NULL::text, p_model_number text DEFAULT NULL::text, p_firmware_version text DEFAULT NULL::text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_device_id UUID;
    v_pin TEXT;
    v_secret TEXT;
BEGIN
    v_pin := LPAD(FLOOR(RANDOM() * 1000000)::TEXT, 6, '0');
    
    -- 64-char hex secret using two UUIDs (no extension needed)
    v_secret := REPLACE(gen_random_uuid()::TEXT, '-', '') || 
                REPLACE(gen_random_uuid()::TEXT, '-', '');

    INSERT INTO wearable_devices (
        patient_id, device_name, manufacturer,
        model_number, firmware_version,
        status, pairing_pin, pin_expires_at, device_secret
    ) VALUES (
        NULL, p_device_name, p_manufacturer,
        p_model_number, p_firmware_version,
        'offline', v_pin, NOW() + INTERVAL '90 seconds', v_secret
    ) RETURNING device_id INTO v_device_id;

    RETURN json_build_object(
        'success', true,
        'device_id', v_device_id,
        'device_secret', v_secret,
        'pairing_pin', v_pin,
        'expires_in_seconds', 90,
        'message', 'Enter this PIN on your MediCloud phone app within 90 seconds.'
    );
END;
$function$;