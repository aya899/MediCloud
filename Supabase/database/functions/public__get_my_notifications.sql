-- =============================================================================
-- Function: public.get_my_notifications
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_my_notifications(p_limit integer DEFAULT 20)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
BEGIN
    RETURN (
        SELECT COALESCE(json_agg(json_build_object(
            'id', n.id,
            'type', n.notification_type,
            'message', n.message,
            'is_read', n.is_read,
            'time', n.created_at
        )), '[]'::json)
        FROM (
            SELECT id, notification_type, message, is_read, created_at
            FROM patient_notifications
            WHERE patient_id = auth.uid()
            ORDER BY created_at DESC
            LIMIT p_limit
        ) n
    );
END;
$function$;