-- =============================================================================
-- Function: public.get_my_device_id
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_my_device_id(p_device_id uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_device_name TEXT;
    v_status TEXT;
    v_patient_id UUID;
BEGIN
    SELECT device_name, status::text, patient_id
    INTO v_device_name, v_status, v_patient_id
    FROM wearable_devices
    WHERE device_id = p_device_id;

    IF v_device_name IS NULL THEN
        RETURN json_build_object(
            'success', false,
            'error', 'No device registered'
        );
    END IF;

    -- Still waiting for phone to verify PIN
    IF v_status = 'offline' THEN
        RETURN json_build_object(
            'success', false,
            'status', 'waiting_for_pairing',
            'error', 'Waiting for PIN verification on phone app'
        );
    END IF;

    RETURN json_build_object(
        'success', true,
        'device_id', p_device_id,
        'device_name', v_device_name,
        'status', v_status,
        'patient_id', v_patient_id
    );
END;
$function$;