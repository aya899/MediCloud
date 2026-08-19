-- =============================================================================
-- Function: public.mark_notification_read
-- =============================================================================

CREATE OR REPLACE FUNCTION public.mark_notification_read(p_notification_id uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
BEGIN
    UPDATE patient_notifications
    SET is_read = true
    WHERE id = p_notification_id AND patient_id = auth.uid();

    RETURN json_build_object('success', true);
END;
$function$;