-- =============================================================================
-- Function: public.update_device_status
-- =============================================================================

CREATE OR REPLACE FUNCTION public.update_device_status(p_device_id uuid, p_status device_status)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
BEGIN
    UPDATE wearable_devices
    SET status = p_status
    WHERE device_id = p_device_id 
      AND patient_id = auth.uid();

    IF NOT FOUND THEN
        RETURN json_build_object('success', false, 'error', 'Device not found');
    END IF;

    RETURN json_build_object('success', true);
END;
$function$;