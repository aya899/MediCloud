-- =============================================================================
-- Function: public.get_my_device_id
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_my_device_id()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_device_id UUID;
    v_device_name TEXT;
    v_status TEXT;
BEGIN
    SELECT device_id, device_name, status::text
    INTO v_device_id, v_device_name, v_status
    FROM wearable_devices
    WHERE patient_id = auth.uid()
    ORDER BY created_at DESC
    LIMIT 1;

    IF v_device_id IS NULL THEN
        RETURN json_build_object(
            'success', false,
            'error', 'No device registered'
        );
    END IF;

    IF v_status = 'offline' THEN
        RETURN json_build_object(
            'success', false,
            'status', 'waiting_for_pairing',
            'error', 'Waiting for PIN verification on phone app'
        );
    END IF;

    RETURN json_build_object(
        'success', true,
        'device_id', v_device_id,
        'device_name', v_device_name,
        'status', v_status
    );
END;
$function$;