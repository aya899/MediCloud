-- =============================================================================
-- Function: public.update_doctor_profile
-- =============================================================================

CREATE OR REPLACE FUNCTION public.update_doctor_profile(p_first_name text DEFAULT NULL::text, p_last_name text DEFAULT NULL::text, p_phone_number text DEFAULT NULL::text, p_photo_url text DEFAULT NULL::text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_doctor_id UUID;
BEGIN
  v_doctor_id := auth.uid();

  IF NOT EXISTS (SELECT 1 FROM doctors WHERE doctor_id = v_doctor_id) THEN
    RETURN json_build_object('success', false, 'error', 'Doctor not found');
  END IF;

  
  UPDATE doctors SET
    first_name   = COALESCE(p_first_name,   first_name),
    last_name    = COALESCE(p_last_name,    last_name),
    phone_number = COALESCE(p_phone_number, phone_number),
    photo_url = COALESCE(p_photo_url, photo_url)
  WHERE doctor_id = v_doctor_id;

  --return new data
  RETURN get_doctor_profile();
END;
$function$;