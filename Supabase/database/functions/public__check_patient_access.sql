-- =============================================================================
-- Function: public.check_patient_access
-- =============================================================================

CREATE OR REPLACE FUNCTION public.check_patient_access(p_patient_id uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_doctor_id        UUID;
  v_access           RECORD;
  is_assigned_doctor BOOLEAN;
BEGIN
  SELECT doctor_id INTO v_doctor_id
  FROM doctors WHERE doctor_id = auth.uid();

  IF v_doctor_id IS NULL THEN
    RETURN json_build_object('hasAccess', false, 'error', 'Doctor not found');
  END IF;

  -- Check that the doctor is the assigned one
  SELECT EXISTS (
    SELECT 1 FROM patients
    WHERE id = p_patient_id AND assigned_doctor_id = v_doctor_id
  ) INTO is_assigned_doctor;

  IF NOT is_assigned_doctor THEN
    RETURN json_build_object(
      'hasAccess', false,
      'error',     'You are not the assigned doctor for this patient'
    );
  END IF;

  -- Another valid access pocket
  SELECT * INTO v_access
  FROM doctor_patient_access
  WHERE doctor_id  = v_doctor_id
    AND patient_id = p_patient_id
    AND expires_at > NOW()
  ORDER BY granted_at DESC
  LIMIT 1;

  IF v_access IS NULL THEN
    RETURN json_build_object(
      'hasAccess',        false,
      'isAssignedDoctor', true,
      'message', 'PIN required to view patient insights'
    );
  END IF;

  RETURN json_build_object(
    'hasAccess',        true,
    'isAssignedDoctor', true,
    'grantedAt',        v_access.granted_at,
    'expiresAt',        v_access.expires_at,
    'message',          'Access valid'
  );
END;
$function$;