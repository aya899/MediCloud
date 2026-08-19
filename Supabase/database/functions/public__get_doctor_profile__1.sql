-- =============================================================================
-- Function: public.get_doctor_profile
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_doctor_profile()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_doctor_id UUID;
  v_profile   JSON;
BEGIN
  v_doctor_id := auth.uid();

  SELECT json_build_object(
    'firstName',       d.first_name,
    'lastName',        d.last_name,
    'email', pr.email,
    'syndicateNumber', d.syndicate_number,
    'gender',          d.gender,
    'birthDate',       d.birth_date,
    'phoneNumber',     d.phone_number,
    'photo', d.photo_url,
    'createdAt',       d.created_at,
    'hospital', CASE
      WHEN h.hospital_id IS NOT NULL THEN json_build_object(
        'hospitalId', h.hospital_id,
        'name',       h.name,
        'city',       h.city,
        'phone',      h.phone
      )
      ELSE NULL
    END
  )
  INTO v_profile
  FROM doctors d
  JOIN profiles pr ON d.doctor_id = pr.id
  LEFT JOIN hospitals h ON h.hospital_id = d.hospital_id
  WHERE d.doctor_id = v_doctor_id;

  IF v_profile IS NULL THEN
    RETURN json_build_object('success', false, 'error', 'Doctor not found');
  END IF;

  RETURN json_build_object('success', true, 'profile', v_profile);
END;
$function$;