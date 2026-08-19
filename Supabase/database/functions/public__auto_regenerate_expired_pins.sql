-- =============================================================================
-- Function: public.auto_regenerate_expired_pins
-- =============================================================================

CREATE OR REPLACE FUNCTION public.auto_regenerate_expired_pins()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_count INT := 0;
BEGIN
    WITH expired AS (
        SELECT device_id
        FROM wearable_devices
        WHERE status = 'offline'
          AND pairing_pin IS NOT NULL
          AND pin_expires_at < NOW()
    )
    UPDATE wearable_devices wd
    SET pairing_pin = LPAD(FLOOR(RANDOM() * 1000000)::TEXT, 6, '0'),
        pin_expires_at = NOW() + INTERVAL '90 seconds'
    FROM expired e
    WHERE wd.device_id = e.device_id;

    GET DIAGNOSTICS v_count = ROW_COUNT;

    RETURN json_build_object('regenerated', v_count, 'ran_at', NOW());
END;
$function$;