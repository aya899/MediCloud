-- =============================================================================
-- Function: public.leave_hospital
-- =============================================================================

CREATE OR REPLACE FUNCTION public.leave_hospital()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_patient_id UUID;
    v_patient_name TEXT;
    v_hospital_id TEXT;
    v_hospital_name TEXT;
    v_doctor_id UUID;
    v_doctor_name TEXT;
    v_pending_doctor_req UUID;
    v_pending_doctor_name TEXT;
    v_pending_doctor_id UUID;
    v_doctor_unassigned BOOLEAN := false;
    v_doctor_request_cancelled BOOLEAN := false;
BEGIN
    v_patient_id := auth.uid();

    SELECT p.first_name || ' ' || p.last_name,
           p.assigned_hospital_id,
           p.assigned_doctor_id,
           h.name,
           d.first_name || ' ' || d.last_name
    INTO v_patient_name, v_hospital_id, v_doctor_id, v_hospital_name, v_doctor_name
    FROM patients p
    LEFT JOIN hospitals h ON p.assigned_hospital_id = h.hospital_id
    LEFT JOIN doctors d ON p.assigned_doctor_id = d.doctor_id
    WHERE p.id = v_patient_id;

    IF v_patient_name IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Patient not found');
    END IF;

    IF v_hospital_id IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'You are not assigned to any hospital');
    END IF;

    -- ★ STEP 1: CLEAR PATIENT ASSIGNMENT FIRST (most critical operation)
    UPDATE patients
    SET assigned_hospital_id = NULL,
        assigned_doctor_id = NULL
    WHERE id = v_patient_id;

    -- ★ STEP 2: Expire doctor PIN access
    IF v_doctor_id IS NOT NULL THEN
        v_doctor_unassigned := true;

        UPDATE doctor_patient_access
        SET expires_at = NOW()
        WHERE doctor_id = v_doctor_id
          AND patient_id = v_patient_id
          AND expires_at > NOW();
    END IF;

    -- ★ STEP 3: Cancel ALL related requests (approved + pending)
    UPDATE hospital_join_requests
    SET status = 'canceled', reviewed_at = NOW()
    WHERE patient_id = v_patient_id
      AND hospital_id = v_hospital_id
      AND status IN ('approved', 'pending');

    -- Cancel approved doctor request
    IF v_doctor_id IS NOT NULL THEN
        UPDATE doctor_followup_requests
        SET status = 'canceled', reviewed_at = NOW()
        WHERE patient_id = v_patient_id
          AND doctor_id = v_doctor_id
          AND status = 'approved';
    END IF;

    -- Cancel pending doctor request
    SELECT dfr.request_id, dfr.doctor_id, d.first_name || ' ' || d.last_name
    INTO v_pending_doctor_req, v_pending_doctor_id, v_pending_doctor_name
    FROM doctor_followup_requests dfr
    JOIN doctors d ON dfr.doctor_id = d.doctor_id
    WHERE dfr.patient_id = v_patient_id
      AND dfr.status = 'pending';

    IF v_pending_doctor_req IS NOT NULL THEN
        UPDATE doctor_followup_requests
        SET status = 'canceled', reviewed_at = NOW()
        WHERE request_id = v_pending_doctor_req;

        v_doctor_request_cancelled := true;
    END IF;

    -- ★ STEP 4: Notifications (wrapped in BEGIN/EXCEPTION so they can't cause rollback)
    BEGIN
        INSERT INTO patient_notifications (patient_id, notification_type, message)
        VALUES (
            v_patient_id,
            'hospital_left',
            'You have left ' || COALESCE(v_hospital_name, 'your hospital') || '. You can browse and join a new hospital.'
        );
    EXCEPTION WHEN OTHERS THEN
        NULL; -- Don't let notification failure rollback the leave
    END;

    BEGIN
        INSERT INTO hospital_notifications (hospital_id, notification_type, title, message)
        VALUES (
            v_hospital_id,
            'patient_left',
            'Patient Left',
            'Patient ' || COALESCE(v_patient_name, 'A patient') || ' has left your hospital.'
        );
    EXCEPTION WHEN OTHERS THEN
        NULL;
    END;

    IF v_doctor_unassigned AND v_doctor_id IS NOT NULL THEN
        BEGIN
            INSERT INTO patient_notifications (patient_id, notification_type, message)
            VALUES (
                v_patient_id,
                'doctor_unassigned',
                'Dr. ' || COALESCE(v_doctor_name, 'your doctor') || ' has been automatically unassigned because you left ' || COALESCE(v_hospital_name, 'your hospital') || '.'
            );
        EXCEPTION WHEN OTHERS THEN NULL;
        END;

        BEGIN
            INSERT INTO doctor_notifications (doctor_id, notification_type, title, message)
            VALUES (
                v_doctor_id,
                'patient_removed',
                'Patient Left Hospital',
                'Patient ' || COALESCE(v_patient_name, 'A patient') || ' has left ' || COALESCE(v_hospital_name, 'the hospital') || ' and has been removed from your follow-up list.'
            );
        EXCEPTION WHEN OTHERS THEN NULL;
        END;
    END IF;

    IF v_doctor_request_cancelled AND v_pending_doctor_id IS NOT NULL THEN
        BEGIN
            INSERT INTO patient_notifications (patient_id, notification_type, message)
            VALUES (
                v_patient_id,
                'doctor_cancelation',
                'Your follow-up request to Dr. ' || COALESCE(v_pending_doctor_name, 'your doctor') || ' has been automatically cancelled because you left ' || COALESCE(v_hospital_name, 'your hospital') || '.'
            );
        EXCEPTION WHEN OTHERS THEN NULL;
        END;

        BEGIN
            INSERT INTO doctor_notifications (doctor_id, notification_type, title, message)
            VALUES (
                v_pending_doctor_id,
                'request_cancelled',
                'Follow-up Request Cancelled',
                'Patient ' || COALESCE(v_patient_name, 'A patient') || ' has cancelled their follow-up request because they left ' || COALESCE(v_hospital_name, 'the hospital') || '.'
            );
        EXCEPTION WHEN OTHERS THEN NULL;
        END;
    END IF;

    RETURN json_build_object(
        'success', true,
        'message', 'You have left ' || COALESCE(v_hospital_name, 'your hospital'),
        'doctor_unassigned', v_doctor_unassigned,
        'doctor_unassigned_name', v_doctor_name,
        'doctor_request_cancelled', v_doctor_request_cancelled,
        'doctor_request_cancelled_name', v_pending_doctor_name,
        'new_state', 'no_hospital'
    );
END;
$function$;