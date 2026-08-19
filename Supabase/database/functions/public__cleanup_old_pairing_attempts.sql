-- =============================================================================
-- Function: public.cleanup_old_pairing_attempts
-- =============================================================================

CREATE OR REPLACE FUNCTION public.cleanup_old_pairing_attempts()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_count INT := 0;
BEGIN
    DELETE FROM wearable_pairing_attempts
    WHERE attempted_at < NOW() - INTERVAL '24 hours';

    GET DIAGNOSTICS v_count = ROW_COUNT;

    RETURN json_build_object('deleted', v_count, 'ran_at', NOW());
END;
$function$;