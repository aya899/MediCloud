-- =============================================================================
-- Function: public.get_device_status
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_device_status()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_result JSON;
BEGIN
    SELECT json_build_object(
        'success', true,
        'device_id', d.device_id,
        'device_name', d.device_name,
        'status', d.status,
        'effective_status', CASE 
            WHEN d.status = 'online' AND d.last_sync_at < NOW() - INTERVAL '5 minutes' 
                THEN 'offline'
            ELSE d.status::text
        END,
        'battery_level', d.battery_level,
        'is_charging', d.is_charging,
        'manufacturer', d.manufacturer,
        'model_number', d.model_number,
        'firmware_version', d.firmware_version,
        'last_sync_at', d.last_sync_at,
        'created_at', d.created_at
    )
    INTO v_result
    FROM wearable_devices d
    WHERE d.patient_id = auth.uid()
      AND d.status IN ('online', 'malfunction')
    ORDER BY d.created_at DESC
    LIMIT 1;

    IF v_result IS NULL THEN
        RETURN json_build_object(
            'success', false,
            'error', 'No active device found'
        );
    END IF;

    RETURN v_result;
END;
$function$;