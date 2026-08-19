-- =============================================================================
-- Function: public.verify_patient_pin
-- =============================================================================

CREATE OR REPLACE FUNCTION public.verify_patient_pin(p_id uuid, entered_pin text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_doctor_id        UUID;
  is_assigned_doctor BOOLEAN;
  is_valid           BOOLEAN;
  v_attempts         INTEGER;
BEGIN
  SELECT doctor_id INTO v_doctor_id
  FROM doctors WHERE doctor_id = auth.uid();

  IF v_doctor_id IS NULL THEN
    RETURN json_build_object('success', false, 'error', 'Doctor not found');
  END IF;

  SELECT EXISTS (
    SELECT 1 FROM patients
    WHERE id = p_id AND assigned_doctor_id = v_doctor_id
  ) INTO is_assigned_doctor;

  IF NOT is_assigned_doctor THEN
    RETURN json_build_object('success', false, 'error', 'You are not the assigned doctor for this patient');
  END IF;

  SELECT COUNT(*) INTO v_attempts
  FROM pin_attempt_logs
  WHERE doctor_id  = v_doctor_id
    AND patient_id = p_id
    AND attempted_at > NOW() - INTERVAL '15 minutes';

  IF v_attempts >= 5 THEN
    RETURN json_build_object(
      'success', false,
      'error',   'Too many failed attempts. Please try again in 15 minutes.',
      'locked',  true
    );
  END IF;

  SELECT EXISTS (
    SELECT 1 FROM patients
    WHERE id       = p_id
      AND pin_code = entered_pin
  ) INTO is_valid;

  IF is_valid THEN
    DELETE FROM pin_attempt_logs
    WHERE doctor_id = v_doctor_id AND patient_id = p_id;

    INSERT INTO doctor_patient_access (doctor_id, patient_id)
    VALUES (v_doctor_id, p_id);


    UPDATE patients
    SET pin_code = NULL
    WHERE id = p_id;

    RETURN json_build_object(
      'success',   true,
      'message',   'Access granted',
      'expiresAt', (SELECT expires_at FROM doctor_patient_access
                    WHERE doctor_id = v_doctor_id AND patient_id = p_id
                    ORDER BY granted_at DESC LIMIT 1)
    );

  ELSE
    INSERT INTO pin_attempt_logs (doctor_id, patient_id)
    VALUES (v_doctor_id, p_id);

    RETURN json_build_object(
      'success',          false,
      'error',            'Incorrect PIN',
      'remainingAttempts', GREATEST(0, 5 - v_attempts - 1)
    );
  END IF;
END;
$function$;