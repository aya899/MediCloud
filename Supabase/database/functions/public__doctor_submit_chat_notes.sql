-- =============================================================================
-- Function: public.doctor_submit_chat_notes
-- =============================================================================

CREATE OR REPLACE FUNCTION public.doctor_submit_chat_notes(p_session_id uuid, p_notes text DEFAULT NULL::text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_patient_id  UUID;
  v_doctor_name TEXT;
  v_final_note  TEXT;
  v_message     TEXT;
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM diagnostic_sessions ds
    JOIN patients p ON p.id = ds.patient_id
    WHERE ds.session_id       = p_session_id
      AND p.assigned_doctor_id = auth.uid()
  ) THEN
    RETURN json_build_object('success', false, 'error', 'Unauthorized');
  END IF;

  v_final_note := COALESCE(NULLIF(TRIM(p_notes), ''), 'Medical Review Complete');

  UPDATE public.diagnostic_sessions
  SET doctor_notes    = v_final_note,
      doctor_decision = 'No ER',
      status          = 'completed',
      completed_at    = NOW()
  WHERE session_id    = p_session_id
  RETURNING patient_id INTO v_patient_id;

  SELECT COALESCE(first_name || ' ' || last_name, 'Your doctor')
  INTO v_doctor_name
  FROM doctors
  WHERE doctor_id = (
    SELECT assigned_doctor_id FROM patients WHERE id = v_patient_id
  );

  v_message := 'Dr. ' || v_doctor_name || ' reviewed your consultation. Note: ' || v_final_note;

  INSERT INTO public.patient_notifications (patient_id, notification_type, message)
  VALUES (v_patient_id, 'doctor_instructions', v_message);

  RETURN json_build_object(
    'success',    true,
    'status',     'completed',
    'notes',      v_final_note,
    'patient_id', v_patient_id
  );
END;
$function$;