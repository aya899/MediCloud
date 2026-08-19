-- =============================================================================
-- Function: public.report_fall_event
-- =============================================================================

CREATE OR REPLACE FUNCTION public.report_fall_event(p_device_id uuid, p_impact_force_g double precision)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    v_patient_id UUID;
BEGIN
    -- Look up the patient linked to this device
    SELECT patient_id INTO v_patient_id
    FROM wearable_devices
    WHERE device_id = p_device_id
      AND status = 'online';

    IF v_patient_id IS NULL THEN
        RETURN json_build_object(
            'success', false,
            'error', 'device_not_found'
        );
    END IF;

    -- Record the fall event
    INSERT INTO fall_events (device_id, patient_id, impact_force_g, detected_at, alert_created)
    VALUES (p_device_id, v_patient_id, p_impact_force_g, NOW(), TRUE);


    RETURN json_build_object(
        'success', true
    );
END;
$function$;