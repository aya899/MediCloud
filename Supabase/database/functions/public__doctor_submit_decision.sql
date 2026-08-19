-- =============================================================================
-- Function: public.doctor_submit_decision
-- =============================================================================

CREATE OR REPLACE FUNCTION public.doctor_submit_decision(p_session_id uuid DEFAULT NULL::uuid, p_reading_id bigint DEFAULT NULL::bigint, p_decision text DEFAULT NULL::text, p_notes text DEFAULT NULL::text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_doctor_id      UUID;
  v_patient_id     UUID;
  v_patient        RECORD;
  v_doctor_name    TEXT;
  v_linked_reading BIGINT;
  v_message        TEXT;
  v_service_key    TEXT;
  v_visit_id       UUID;
BEGIN
  v_doctor_id := auth.uid();

  IF v_doctor_id IS NULL THEN
    RETURN json_build_object('success', false, 'error', 'Authentication required');
  END IF;

  IF p_session_id IS NULL AND p_reading_id IS NULL THEN
    RETURN json_build_object('success', false, 'error', 'Either session_id or reading_id is required');
  END IF;

  IF p_decision IS NULL OR p_decision NOT IN ('ER', 'No ER') THEN
    RETURN json_build_object('success', false, 'error', 'Decision must be ER or No ER');
  END IF;

  -- -------------------------------------------------------------------------
  -- PATH 1: session exists
  -- -------------------------------------------------------------------------
  IF p_session_id IS NOT NULL THEN

    SELECT ds.patient_id, ds.trigger_reading_id
    INTO v_patient_id, v_linked_reading
    FROM diagnostic_sessions ds
    JOIN patients p ON p.id = ds.patient_id
    WHERE ds.session_id        = p_session_id
      AND p.assigned_doctor_id = v_doctor_id;

    IF v_patient_id IS NULL THEN
      RETURN json_build_object('success', false, 'error', 'Session not found or not your patient');
    END IF;

    UPDATE diagnostic_sessions
    SET doctor_decision = p_decision,
        doctor_notes    = COALESCE(NULLIF(TRIM(p_notes), ''), 'Decision recorded'),
        status          = 'completed',
        completed_at    = NOW()
    WHERE session_id = p_session_id
      AND status IN ('emergency_stop', 'awaiting_ai', 'in_progress', 'completed', 'cancelled');

    IF v_linked_reading IS NOT NULL THEN
      UPDATE heart_health_readings
      SET is_acknowledged = true
      WHERE id             = v_linked_reading
        AND reading_status IN ('critical', 'warning');
    END IF;

  -- -------------------------------------------------------------------------
  -- PATH 2: no session
  -- -------------------------------------------------------------------------
  ELSE

    SELECT hr.patient_id INTO v_patient_id
    FROM heart_health_readings hr
    JOIN patients p ON p.id = hr.patient_id
    WHERE hr.id                = p_reading_id
      AND p.assigned_doctor_id = v_doctor_id;

    IF v_patient_id IS NULL THEN
      RETURN json_build_object('success', false, 'error', 'Reading not found or not your patient');
    END IF;

    UPDATE emergency_alerts
    SET is_acknowledged    = true,
        acknowledged_by    = 'doctor',
        acknowledged_by_id = v_doctor_id,
        acknowledged_at    = NOW()
    WHERE alert_id IN (
      SELECT alert_id FROM emergency_alerts
      WHERE patient_id      = v_patient_id
        AND is_acknowledged = false
        AND created_at      >= NOW() - INTERVAL '24 hours'
      ORDER BY created_at DESC
      LIMIT 1
    );

    UPDATE heart_health_readings
    SET is_acknowledged = true
    WHERE id             = p_reading_id
      AND reading_status IN ('critical', 'warning');

  END IF;

  -- Get patient and doctor info
  SELECT first_name, last_name, assigned_hospital_id INTO v_patient
  FROM patients WHERE id = v_patient_id;

  SELECT first_name || ' ' || last_name INTO v_doctor_name
  FROM doctors WHERE doctor_id = v_doctor_id;

  -- -------------------------------------------------------------------------
  -- ER DECISION — pause at awaiting_patient_location, do NOT dispatch yet
  -- -------------------------------------------------------------------------
  IF p_decision = 'ER' THEN

    -- Check for existing pending visit
    SELECT visit_id INTO v_visit_id
    FROM hospital_visits
    WHERE patient_id = v_patient_id
      AND status     = 'awaiting_patient_location';

    IF v_visit_id IS NULL THEN
      -- First ER press — create the pending visit
      INSERT INTO hospital_visits (
        session_id, trigger_reading_id, patient_id, doctor_id, hospital_id, status
      ) VALUES (
        p_session_id,
        COALESCE(p_reading_id, v_linked_reading),
        v_patient_id,
        v_doctor_id,
        v_patient.assigned_hospital_id,
        'awaiting_patient_location'
      )
      RETURNING visit_id INTO v_visit_id;

      BEGIN
        INSERT INTO visit_status_history (
          visit_id, old_status, new_status, changed_by_role, changed_by_id, notes
        ) VALUES (
          v_visit_id, NULL, 'awaiting_patient_location', 'doctor', v_doctor_id::text,
          'Doctor ' || v_doctor_name || ' decided ER — waiting for patient GPS'
        );
      EXCEPTION WHEN OTHERS THEN NULL;
      END;

    ELSE
      -- Repeat ER press — re-set the same status to fire a Realtime UPDATE
      -- so the patient app receives the event even if it missed the first one
      UPDATE hospital_visits
      SET status     = 'awaiting_patient_location',
          updated_at = NOW()
      WHERE visit_id = v_visit_id;

    END IF;

    -- Notify patient to open app and share location
    INSERT INTO patient_notifications (patient_id, notification_type, message, is_read)
    VALUES (
      v_patient_id,
      'doctor_decision',
      'Dr. ' || v_doctor_name || ' has decided you need emergency care. ' ||
      'Please open the app to share your location so an ambulance can reach you.' ||
      CASE
        WHEN p_notes IS NOT NULL AND TRIM(p_notes) != ''
        THEN ' Note: ' || p_notes
        ELSE ''
      END,
      false
    );

    RETURN json_build_object(
      'success',  true,
      'decision', 'ER',
      'visit_id', v_visit_id,
      'status',   'awaiting_patient_location',
      'message',  'ER decision recorded — waiting for patient location before dispatch'
    );

  -- -------------------------------------------------------------------------
  -- NO ER DECISION — unchanged
  -- -------------------------------------------------------------------------
  ELSE

    v_message := 'Dr. ' || v_doctor_name || ' reviewed your alert. No ER visit needed.' ||
      CASE
        WHEN p_notes IS NOT NULL AND TRIM(p_notes) != ''
        THEN ' Note: ' || p_notes
        ELSE ''
      END;

    INSERT INTO patient_notifications (patient_id, notification_type, message, is_read)
    VALUES (v_patient_id, 'doctor_decision', v_message, false);

    RETURN json_build_object(
      'success',  true,
      'decision', 'No ER',
      'message',  'Decision recorded — no ambulance dispatched'
    );

  END IF;
END;
$function$;