-- =============================================================================
-- Function: public.deactivate_wearable_device
-- =============================================================================

CREATE OR REPLACE FUNCTION public.deactivate_wearable_device(p_device_id uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_patient_id UUID;
    v_device_name TEXT;
BEGIN
    SELECT wd.patient_id, wd.device_name
    INTO v_patient_id, v_device_name
    FROM wearable_devices wd
    WHERE wd.device_id = p_device_id;

    IF v_patient_id IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Device not found');
    END IF;

    IF v_patient_id != auth.uid() THEN
        RETURN json_build_object('success', false, 'error', 'Not your device');
    END IF;

    UPDATE emergency_alerts SET device_id = NULL WHERE device_id = p_device_id;
    UPDATE heart_health_readings SET device_id = NULL WHERE device_id = p_device_id;
    DELETE FROM wearable_devices WHERE device_id = p_device_id;

    INSERT INTO patient_notifications (patient_id, notification_type, message)
    VALUES (
        v_patient_id,
        'device_status',
        'Your wearable device "' || COALESCE(v_device_name, 'Unknown') || 
        '" has been disconnected and removed. Health monitoring is paused.'
    );

    RETURN json_build_object('success', true, 'message', 'Device disconnected and removed successfully');
END;
$function$;