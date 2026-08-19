-- =============================================================================
-- Function: public.update_ambulance_phase
-- =============================================================================

CREATE OR REPLACE FUNCTION public.update_ambulance_phase(p_dispatch_id uuid, p_new_phase text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_dispatch RECORD;
    v_visit RECORD;
    v_new_visit_status TEXT;
    v_notification_message TEXT;
    v_hospital_name TEXT;
    v_patient_name TEXT;
    v_valid_transition BOOLEAN := false;
BEGIN
    --  Get current dispatch + visit info
    SELECT ad.dispatch_id, ad.phase, ad.visit_id, ad.eta_minutes
    INTO v_dispatch
    FROM ambulance_dispatches ad
    WHERE ad.dispatch_id = p_dispatch_id;

    IF v_dispatch IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Dispatch not found');
    END IF;

    SELECT hv.visit_id, hv.patient_id, hv.hospital_id, hv.doctor_id, hv.status
    INTO v_visit
    FROM hospital_visits hv
    WHERE hv.visit_id = v_dispatch.visit_id;

    -- Get names for notifications
    SELECT name INTO v_hospital_name FROM hospitals WHERE hospital_id = v_visit.hospital_id;
    SELECT first_name || ' ' || last_name INTO v_patient_name FROM patients WHERE id = v_visit.patient_id;

    -- Validate phase transition
    -- Only allow valid forward transitions
    v_valid_transition := CASE
        WHEN v_dispatch.phase = 'dispatched'           AND p_new_phase = 'en_route_to_patient'  THEN true
        WHEN v_dispatch.phase = 'en_route_to_patient'  AND p_new_phase = 'arrived_at_patient'   THEN true
        WHEN v_dispatch.phase = 'arrived_at_patient'   AND p_new_phase = 'transporting'         THEN true
        WHEN v_dispatch.phase = 'transporting'         AND p_new_phase = 'arrived_at_hospital'  THEN true
        WHEN v_dispatch.phase = 'arrived_at_hospital'  AND p_new_phase = 'completed'            THEN true
        ELSE false
    END;

    IF NOT v_valid_transition THEN
        RETURN json_build_object(
            'success', false,
            'error', 'Invalid phase transition: ' || v_dispatch.phase || ' → ' || p_new_phase
        );
    END IF;

    --  Map phase → visit status
    v_new_visit_status := CASE p_new_phase
        WHEN 'en_route_to_patient'  THEN 'ambulance_en_route'
        WHEN 'arrived_at_patient'   THEN 'ambulance_arrived_patient'
        WHEN 'transporting'         THEN 'transporting_to_hospital'
        WHEN 'arrived_at_hospital'  THEN 'arrived_at_er'
        WHEN 'completed'            THEN NULL  -- no visit status change
    END;

    -- Notification message per phase
    v_notification_message := CASE p_new_phase
        WHEN 'en_route_to_patient'  THEN '🚑 Ambulance is on the way to you! ETA: ' || v_dispatch.eta_minutes || ' min'
        WHEN 'arrived_at_patient'   THEN '🚑 Ambulance has arrived at your location'
        WHEN 'transporting'         THEN '🚑 You are being transported to ' || v_hospital_name
        WHEN 'arrived_at_hospital'  THEN '🏥 You have arrived at ' || v_hospital_name || ' ER'
        ELSE NULL
    END;

    --  Update ambulance phase
    UPDATE ambulance_dispatches
    SET phase = p_new_phase,
        -- When arrived at hospital, set remaining distance/eta to 0
        distance_remaining_km = CASE WHEN p_new_phase = 'arrived_at_hospital' THEN 0 ELSE distance_remaining_km END,
        eta_minutes = CASE WHEN p_new_phase = 'arrived_at_hospital' THEN 0 ELSE eta_minutes END,
        expires_at = CASE WHEN p_new_phase = 'completed' THEN now() ELSE expires_at END 
    WHERE dispatch_id = p_dispatch_id;

    --  Update visit status 
    IF v_new_visit_status IS NOT NULL THEN
        -- Update the visit
        UPDATE hospital_visits
        SET status = v_new_visit_status
        WHERE visit_id = v_visit.visit_id;

        -- Log the status change in history
        INSERT INTO visit_status_history (
            visit_id, old_status, new_status, changed_by_role, changed_by_id, notes
        ) VALUES (
            v_visit.visit_id,
            v_visit.status,         -- old status from the visit
            v_new_visit_status,     -- new status we just set
            'system',               -- ambulance simulation is "system"
            NULL,                   -- no specific user
            'Ambulance phase: ' || p_new_phase
        );
    END IF;

    --Send notifications
    IF v_notification_message IS NOT NULL THEN
        -- Notify patient
        INSERT INTO patient_notifications (id, patient_id, notification_type, message, is_read)
        VALUES (
            gen_random_uuid(),
            v_visit.patient_id,
            'ambulance_update',
            v_notification_message,
            false
        );

        -- Notify doctor
        INSERT INTO doctor_notifications (id, doctor_id, notification_type, title, message, is_read)
        VALUES (
            gen_random_uuid(),
            v_visit.doctor_id,
            'ambulance_update',
            'Ambulance Update',
            v_patient_name || ': ' || v_notification_message,
            false
        );
    END IF;

    -- Special: notify hospital when ambulance is arriving
    IF p_new_phase = 'transporting' THEN
        INSERT INTO hospital_notifications (id, hospital_id, notification_type, title, message, is_read)
        VALUES (
            gen_random_uuid(),
            v_visit.hospital_id,
            'ambulance_incoming',
            'Ambulance en route to your ER',
            '🚑 ' || v_patient_name || ' is being transported to your ER. ETA: ' || v_dispatch.eta_minutes || ' min',
            false
        );
    END IF;

    IF p_new_phase = 'arrived_at_hospital' THEN
        INSERT INTO hospital_notifications (id, hospital_id, notification_type, title, message, is_read)
        VALUES (
            gen_random_uuid(),
            v_visit.hospital_id,
            'patient_arrived_er',
            'Patient arrived at ER',
            '🏥 ' || v_patient_name || ' has arrived at your ER entrance',
            false
        );
    END IF;

    RETURN json_build_object(
        'success', true,
        'phase', p_new_phase,
        'visit_status', v_new_visit_status,
        'message', 'Phase updated successfully'
    );
END;
$function$;