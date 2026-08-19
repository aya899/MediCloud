-- =============================================================================
-- Function: public.mark_all_doctor_notifications_read
-- =============================================================================

CREATE OR REPLACE FUNCTION public.mark_all_doctor_notifications_read()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_doctor_id UUID;
  v_count     INTEGER;
BEGIN
  SELECT doctor_id INTO v_doctor_id
  FROM doctors WHERE doctor_id = auth.uid();

  IF v_doctor_id IS NULL THEN
    RETURN json_build_object('success', false, 'error', 'Doctor not found');
  END IF;

  UPDATE doctor_notifications
  SET    is_read = true
  WHERE  doctor_id = v_doctor_id
    AND  is_read   = false;

  GET DIAGNOSTICS v_count = ROW_COUNT;

  RETURN json_build_object(
    'success', true,
    'message', v_count || ' notifications marked as read'
  );
END;
$function$;