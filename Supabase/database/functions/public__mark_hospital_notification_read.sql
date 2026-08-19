-- =============================================================================
-- Function: public.mark_hospital_notification_read
-- =============================================================================

CREATE OR REPLACE FUNCTION public.mark_hospital_notification_read(p_notification_id uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_hospital_id TEXT;
BEGIN
    v_hospital_id := auth.uid()::text;

    UPDATE hospital_notifications
    SET is_read = true
    WHERE id = p_notification_id
      AND hospital_id = v_hospital_id;

    IF NOT FOUND THEN
        RETURN json_build_object('success', false, 'error', 'Notification not found');
    END IF;

    RETURN json_build_object('success', true, 'message', 'Notification marked as read');
END;
$function$;