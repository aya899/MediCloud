-- =============================================================================
-- Function: public.get_hospital_notifications
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_hospital_notifications(p_limit integer DEFAULT 50)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_hospital_id TEXT;
    v_result JSON;
BEGIN

    SELECT hospital_id INTO v_hospital_id
    FROM hospitals
    WHERE auth_id = auth.uid();

    IF v_hospital_id IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Hospital not found');
    END IF;

    SELECT COALESCE(json_agg(json_build_object(
        'id', hn.id,
        'notification_type', hn.notification_type,
        'title', hn.title,
        'message', hn.message,
        'is_read', hn.is_read,
        'created_at', hn.created_at
    ) ORDER BY hn.created_at DESC), '[]'::json)
    INTO v_result
    FROM hospital_notifications hn
    WHERE hn.hospital_id = v_hospital_id
    LIMIT p_limit;

    RETURN json_build_object(
        'success', true,
        'notifications', v_result,
        'unread_count', (
            SELECT count(*)::int FROM hospital_notifications
            WHERE hospital_id = v_hospital_id AND is_read = false
        )
    );
END;
$function$;