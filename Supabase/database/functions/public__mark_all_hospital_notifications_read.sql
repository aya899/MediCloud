-- =============================================================================
-- Function: public.mark_all_hospital_notifications_read
-- =============================================================================

CREATE OR REPLACE FUNCTION public.mark_all_hospital_notifications_read()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_hospital_id TEXT;
    v_count INT;
BEGIN
    SELECT hospital_id INTO v_hospital_id
    FROM hospitals
    WHERE auth_id = auth.uid();

    IF v_hospital_id IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Hospital not found');
    END IF;

    UPDATE hospital_notifications
    SET is_read = true
    WHERE hospital_id = v_hospital_id
      AND is_read = false;

    GET DIAGNOSTICS v_count = ROW_COUNT;

    RETURN json_build_object(
        'success', true,
        'message', v_count || ' notifications marked as read'
    );
END;
$function$;