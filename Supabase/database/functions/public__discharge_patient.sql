-- =============================================================================
-- Function: public.discharge_patient
-- =============================================================================

CREATE OR REPLACE FUNCTION public.discharge_patient(p_visit_id uuid, p_summary text DEFAULT NULL::text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_hospital_id TEXT;
    v_visit RECORD;
    v_patient_name TEXT;
    v_hospital_name TEXT;
BEGIN
    -- AUTH: Hospital check (standard pattern)
    SELECT hospital_id INTO v_hospital_id
    FROM hospitals
    WHERE auth_id = auth.uid();

    IF v_hospital_id IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Hospital not found for authenticated user');
    END IF;

    -- Get visit + verify ownership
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

    -- Can't discharge already closed visits
    IF v_visit.status IN ('discharged', 'admitted_inpatient', 'transferred', 'cancelled') THEN
        RETURN json_build_object('success', false, 'error', 'Visit is already closed: ' || v_visit.status);
    END IF;

    -- Get names for notifications
    SELECT first_name || ' ' || last_name INTO v_patient_name 
    FROM patients WHERE id = v_visit.patient_id;
    
    SELECT name INTO v_hospital_name 
    FROM hospitals WHERE hospital_id = v_hospital_id;

    -- 1. Update visit status + discharge summary
    UPDATE hospital_visits
    SET status = 'discharged',
        discharge_summary = p_summary
    WHERE visit_id = p_visit_id;

    -- 2. Mark ambulance dispatch as completed
    UPDATE ambulance_dispatches
    SET phase = 'completed',
        eta_minutes = 0,
        distance_remaining_km = 0
    WHERE visit_id = p_visit_id
      AND phase != 'completed';

    -- 3. Log in history
    INSERT INTO visit_status_history (
        visit_id, old_status, new_status, changed_by_role, changed_by_id, notes
    ) VALUES (
        p_visit_id,
        v_visit.status,
        'discharged',
        'hospital',
        v_hospital_id,
        COALESCE(p_summary, 'Patient discharged')
    );

    -- 4. Notify patient
    INSERT INTO patient_notifications (id, patient_id, notification_type, message, is_read)
    VALUES (
        gen_random_uuid(),
        v_visit.patient_id,
        'visit_discharged',
        '✅ You have been discharged from ' || v_hospital_name || '.' ||
        CASE WHEN p_summary IS NOT NULL THEN ' Summary: ' || p_summary ELSE '' END,
        false
    );

    -- 5. Notify doctor
    IF v_visit.doctor_id IS NOT NULL THEN
        INSERT INTO doctor_notifications (id, doctor_id, notification_type, title, message, is_read)
        VALUES (
            gen_random_uuid(),
            v_visit.doctor_id,
            'visit_discharged',
            'Patient Discharged',
            v_patient_name || ' has been discharged from ' || v_hospital_name || '.' ||
            CASE WHEN p_summary IS NOT NULL THEN ' Summary: ' || p_summary ELSE '' END,
            false
        );
    END IF;

    RETURN json_build_object(
        'success', true,
        'visit_id', p_visit_id,
        'status', 'discharged',
        'message', v_patient_name || ' has been discharged'
    );
END;
$function$;