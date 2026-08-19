-- =============================================================================
-- Function: public.update_visit_status
-- =============================================================================

CREATE OR REPLACE FUNCTION public.update_visit_status(p_visit_id uuid, p_new_status text, p_notes text DEFAULT NULL::text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_hospital_id TEXT;
    v_visit RECORD;
    v_patient_name TEXT;
    v_valid_transition BOOLEAN := false;
    v_status_label TEXT;
BEGIN
    SELECT hospital_id INTO v_hospital_id
    FROM hospitals
    WHERE auth_id = auth.uid();

    IF v_hospital_id IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Hospital not found for authenticated user');
    END IF;

    --  Get the visit + verify ownership
    SELECT visit_id, patient_id, hospital_id, doctor_id, status
    INTO v_visit
    FROM hospital_visits
    WHERE visit_id = p_visit_id;

    IF v_visit IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Visit not found');
    END IF;

    IF v_visit.hospital_id != v_hospital_id THEN
        RETURN json_build_object('success', false, 'error', 'This visit belongs to another hospital');
    END IF;

    -- Can't update terminal statuses
    IF v_visit.status IN ('discharged', 'admitted_inpatient', 'transferred', 'cancelled') THEN
        RETURN json_build_object('success', false, 'error', 'Visit is already closed: ' || v_visit.status);
    END IF;

    -- Validate transition
    -- Valid forward transitions (hospital-controlled):
    -- Also allow cancel from any active status
    v_valid_transition := CASE
        WHEN v_visit.status = 'arrived_at_er'          AND p_new_status = 'triage'                  THEN true
        WHEN v_visit.status = 'triage'                  AND p_new_status = 'under_examination'       THEN true
        WHEN v_visit.status = 'under_examination'       AND p_new_status = 'treatment_in_progress'   THEN true
        WHEN v_visit.status = 'under_examination'       AND p_new_status = 'discharged'              THEN true  -- skip treatment
        WHEN v_visit.status = 'treatment_in_progress'   AND p_new_status = 'under_observation'       THEN true
        WHEN v_visit.status = 'treatment_in_progress'   AND p_new_status = 'discharged'              THEN true
        WHEN v_visit.status = 'under_observation'       AND p_new_status = 'stable_recovery'         THEN true
        WHEN v_visit.status = 'under_observation'       AND p_new_status = 'discharged'              THEN true
        WHEN v_visit.status = 'stable_recovery'         AND p_new_status = 'discharged'              THEN true
        WHEN v_visit.status = 'stable_recovery'         AND p_new_status = 'admitted_inpatient'      THEN true
        WHEN v_visit.status = 'stable_recovery'         AND p_new_status = 'transferred'             THEN true
        -- Cancel from any active status
        WHEN p_new_status = 'cancelled'                                                               THEN true
        ELSE false
    END;

    IF NOT v_valid_transition THEN
        RETURN json_build_object(
            'success', false,
            'error', 'Invalid transition: ' || v_visit.status || ' → ' || p_new_status
        );
    END IF;

    -- Get patient name for notifications
    SELECT first_name || ' ' || last_name INTO v_patient_name
    FROM patients WHERE id = v_visit.patient_id;

    -- Human-readable status label
    v_status_label := CASE p_new_status
        WHEN 'triage'                  THEN 'Triage'
        WHEN 'under_examination'       THEN 'Under Examination'
        WHEN 'treatment_in_progress'   THEN 'Treatment In Progress'
        WHEN 'under_observation'       THEN 'Under Observation'
        WHEN 'stable_recovery'         THEN 'Stable Recovery'
        WHEN 'discharged'              THEN 'Discharged'
        WHEN 'admitted_inpatient'      THEN 'Admitted as Inpatient'
        WHEN 'transferred'             THEN 'Transferred'
        WHEN 'cancelled'               THEN 'Cancelled'
        ELSE p_new_status
    END;

    --  Update the visit
    UPDATE hospital_visits
    SET status = p_new_status
    WHERE visit_id = p_visit_id;

    -- Log in history
    INSERT INTO visit_status_history (
        visit_id, old_status, new_status, changed_by_role, changed_by_id, notes
    ) VALUES (
        p_visit_id,
        v_visit.status,
        p_new_status,
        'hospital',
        v_hospital_id,  -- hospital_id is TEXT, matches changed_by_id TEXT
        p_notes
    );

    -- Notify patient
    INSERT INTO patient_notifications (id, patient_id, notification_type, message, is_read)
    VALUES (
        gen_random_uuid(),
        v_visit.patient_id,
        'visit_status_update',
        '🏥 Your status has been updated to: ' || v_status_label ||
        CASE WHEN p_notes IS NOT NULL THEN '. Note: ' || p_notes ELSE '' END,
        false
    );

    -- Notify doctor
    IF v_visit.doctor_id IS NOT NULL THEN
        INSERT INTO doctor_notifications (id, doctor_id, notification_type, title, message, is_read)
        VALUES (
            gen_random_uuid(),
            v_visit.doctor_id,
            'visit_status_update',
            'Patient Status Update',
            v_patient_name || ' → ' || v_status_label ||
            CASE WHEN p_notes IS NOT NULL THEN '. Note: ' || p_notes ELSE '' END,
            false
        );
    END IF;

    RETURN json_build_object(
        'success', true,
        'visit_id', p_visit_id,
        'old_status', v_visit.status,
        'new_status', p_new_status,
        'message', 'Status updated to: ' || v_status_label
    );
END;
$function$;