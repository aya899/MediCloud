-- =============================================================================
-- Function: public.get_doctor_notifications
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_doctor_notifications(p_limit integer DEFAULT 20, p_offset integer DEFAULT 0)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_doctor_id UUID;
  v_notifications JSON;
  v_total INTEGER;
  v_unread INTEGER;
BEGIN
  SELECT doctor_id INTO v_doctor_id
  FROM doctors WHERE doctor_id = auth.uid();

  IF v_doctor_id IS NULL THEN
    RETURN json_build_object('success', false, 'error', 'Doctor not found');
  END IF;

  SELECT COUNT(*) INTO v_total
  FROM doctor_notifications
  WHERE doctor_id = v_doctor_id;

  -- Capture unread count for the badge
  SELECT COUNT(*) INTO v_unread
  FROM doctor_notifications
  WHERE doctor_id = v_doctor_id
    AND is_read   = false;

  SELECT json_agg(
    json_build_object(
      'notificationId', n.id,
      'type',  n.notification_type,
      'title',  n.title,
      'message', n.message,
      'isRead',  n.is_read,
      'referenceId', n.reference_id,
      'createdAt', n.created_at
    )
    ORDER BY n.created_at DESC
  )
  INTO v_notifications
  FROM doctor_notifications n
  WHERE n.doctor_id = v_doctor_id
  LIMIT p_limit OFFSET p_offset;

  -- Nothing marked as read here —> only when doctor taps a notification

  RETURN json_build_object(
    'success', true,
    'total', v_total,
    'unreadCount', v_unread,
    'limit', p_limit,
    'offset',  p_offset,
    'notifications', COALESCE(v_notifications, '[]'::JSON)
  );
END;
$function$;