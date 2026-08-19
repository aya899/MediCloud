-- =============================================================================
-- Function: public.read_doctor_notification
-- =============================================================================

CREATE OR REPLACE FUNCTION public.read_doctor_notification(p_notification_id uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_doctor_id UUID;
  v_updated   INTEGER;
BEGIN
  SELECT doctor_id INTO v_doctor_id
  FROM doctors WHERE doctor_id = auth.uid();

  IF v_doctor_id IS NULL THEN
    RETURN json_build_object('success', false, 'error', 'Doctor not found');
  END IF;

  -- Mark only this specific notification as read
  UPDATE doctor_notifications
  SET    is_read = true
  WHERE  id  = p_notification_id
    AND  doctor_id = v_doctor_id
    AND  is_read   = false;

  GET DIAGNOSTICS v_updated = ROW_COUNT;

  -- v_updated = 0 means either already read or not found — both are fine
  RETURN json_build_object(
    'success', true,
    'marked',  v_updated > 0   -- true = was unread and just marked
                               -- false = was already read before
  );
END;
$function$;