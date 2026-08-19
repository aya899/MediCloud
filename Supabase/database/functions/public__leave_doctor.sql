-- =============================================================================
-- Function: public.leave_doctor
-- =============================================================================

CREATE OR REPLACE FUNCTION public.leave_doctor()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_patient_id UUID;
    v_patient_name TEXT;
    v_doctor_id UUID;
    v_doctor_name TEXT;
    v_hospital_name TEXT;
BEGIN
    v_patient_id := auth.uid();

    SELECT p.first_name || ' ' || p.last_name,
           p.assigned_doctor_id,
           d.first_name || ' ' || d.last_name,
           COALESCE(h.name, '')
    INTO v_patient_name, v_doctor_id, v_doctor_name, v_hospital_name
    FROM patients p
    LEFT JOIN doctors d ON p.assigned_doctor_id = d.doctor_id
    LEFT JOIN hospitals h ON p.assigned_hospital_id = h.hospital_id
    WHERE p.id = v_patient_id;

    IF v_patient_name IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Patient not found');
    END IF;

    IF v_doctor_id IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'You are not assigned to any doctor');
    END IF;

    UPDATE patients
    SET assigned_doctor_id = NULL
    WHERE id = v_patient_id;

    UPDATE doctor_patient_access
    SET expires_at = NOW()
    WHERE doctor_id = v_doctor_id
      AND patient_id = v_patient_id
      AND expires_at > NOW();

    UPDATE doctor_followup_requests
    SET status = 'canceled', reviewed_at = NOW()
    WHERE patient_id = v_patient_id
      AND doctor_id = v_doctor_id
      AND status = 'approved';

    INSERT INTO patient_notifications (patient_id, notification_type, message)
    VALUES (
        v_patient_id,
        'doctor_unassigned',
        'You have left Dr. ' || v_doctor_name || '. You can select a new doctor from your hospital.'
    );

    INSERT INTO doctor_notifications (doctor_id, notification_type, title, message)
    VALUES (
        v_doctor_id,
        'patient_removed',
        'Patient Left',
        'Patient ' || v_patient_name || ' has left your follow-up list.'
    );

    RETURN json_build_object(
        'success', true,
        'message', 'You have left Dr. ' || v_doctor_name,
        'new_state', 'hospital_assigned'
    );
END;
$function$;