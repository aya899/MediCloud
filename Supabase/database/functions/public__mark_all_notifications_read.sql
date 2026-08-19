-- =============================================================================
-- Function: public.mark_all_notifications_read
-- =============================================================================

CREATE OR REPLACE FUNCTION public.mark_all_notifications_read()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
BEGIN
    UPDATE patient_notifications
    SET is_read = true
    WHERE patient_id = auth.uid() AND is_read = false;

    RETURN json_build_object('success', true);
END;
$function$;