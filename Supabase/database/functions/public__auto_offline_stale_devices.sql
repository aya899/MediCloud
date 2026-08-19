-- =============================================================================
-- Function: public.auto_offline_stale_devices
-- =============================================================================

CREATE OR REPLACE FUNCTION public.auto_offline_stale_devices()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_count INT := 0;
BEGIN
    UPDATE wearable_devices
    SET status = 'offline'
    WHERE status = 'online'
      AND last_sync_at < NOW() - INTERVAL '5 minutes';

    GET DIAGNOSTICS v_count = ROW_COUNT;

    RETURN json_build_object('marked_offline', v_count, 'ran_at', NOW());
END;
$function$;