-- =============================================================================
-- Function: public.cancel_join_requests
-- =============================================================================

CREATE OR REPLACE FUNCTION public.cancel_join_requests(p_request_id uuid, p_request_type text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_patient_id UUID;
    v_status TEXT;
    v_hospital_id TEXT;
    v_hospital_name TEXT;
    v_doctor_request_id UUID;
    v_doctor_name TEXT;
    v_assigned_doctor_id UUID;
    v_assigned_doctor_name TEXT;
    v_cancel_doctor_id UUID;
    v_doctor_cancelled BOOLEAN := false;
    v_doctor_unassigned BOOLEAN := false;
BEGIN
    IF p_request_type = 'hospital' THEN
        SELECT hjr.patient_id, hjr.status, hjr.hospital_id, h.name
        INTO v_patient_id, v_status, v_hospital_id, v_hospital_name
        FROM hospital_join_requests hjr
        JOIN hospitals h ON hjr.hospital_id = h.hospital_id
        WHERE hjr.request_id = p_request_id;

    ELSIF p_request_type = 'doctor' THEN
        SELECT patient_id, status
        INTO v_patient_id, v_status
        FROM doctor_followup_requests
        WHERE request_id = p_request_id;

    ELSE
        RETURN json_build_object('success', false, 'error', 'Invalid request type. Use hospital or doctor');
    END IF;

    -- Validations
    IF v_patient_id IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Request not found');
    END IF;

    IF v_patient_id != auth.uid() THEN
        RETURN json_build_object('success', false, 'error', 'Unauthorized');
    END IF;     

    IF v_status != 'pending' THEN
        RETURN json_build_object('success', false, 'error', 'Can only cancel pending requests');
    END IF;

    -- CANCEL HOSPITAL REQUEST
    IF p_request_type = 'hospital' THEN

        -- 1. Cancel the pending hospital request
        UPDATE hospital_join_requests
        SET status = 'canceled', reviewed_at = NOW()
        WHERE request_id = p_request_id;

        -- Also mark any approved request for same hospital as canceled
        UPDATE hospital_join_requests
        SET status = 'canceled', reviewed_at = NOW()
        WHERE patient_id = auth.uid()
          AND hospital_id = v_hospital_id
          AND status = 'approved';

        -- Notify patient
        INSERT INTO patient_notifications (patient_id, notification_type, message)
        VALUES (
            auth.uid(),
            'hospital_cancelation',
            'Your request to join ' || v_hospital_name || ' has been cancelled.'
        );

        -- Notify hospital
        INSERT INTO hospital_notifications (hospital_id, notification_type, title, message)
        VALUES (
            v_hospital_id,
            'join_request_cancelled',
            'Join Request Cancelled',
            'A patient has cancelled their join request.'
        );

        -- 2. Check for ASSIGNED doctor → unassign + notify both
        SELECT p.assigned_doctor_id, d.first_name || ' ' || d.last_name
        INTO v_assigned_doctor_id, v_assigned_doctor_name
        FROM patients p
        LEFT JOIN doctors d ON p.assigned_doctor_id = d.doctor_id
        WHERE p.id = auth.uid()
          AND p.assigned_doctor_id IS NOT NULL;

        IF v_assigned_doctor_id IS NOT NULL THEN
            UPDATE patients
            SET assigned_doctor_id = NULL
            WHERE id = auth.uid();

            -- Mark approved doctor request as canceled
            UPDATE doctor_followup_requests
            SET status = 'canceled', reviewed_at = NOW()
            WHERE patient_id = auth.uid()
              AND doctor_id = v_assigned_doctor_id
              AND status = 'approved';

            -- Expire PIN access
            UPDATE doctor_patient_access
            SET expires_at = NOW()
            WHERE doctor_id = v_assigned_doctor_id
              AND patient_id = auth.uid()
              AND expires_at > NOW();

            v_doctor_unassigned := true;

            INSERT INTO patient_notifications (patient_id, notification_type, message)
            VALUES (
                auth.uid(),
                'doctor_unassigned',
                'Dr. ' || v_assigned_doctor_name || ' has been automatically unassigned because you cancelled your hospital request to ' || v_hospital_name || '.'
            );

            INSERT INTO doctor_notifications (doctor_id, notification_type, title, message)
            VALUES (
                v_assigned_doctor_id,
                'patient_removed',
                'Patient Removed',
                'A patient has been removed from your follow-up list because they cancelled their hospital membership at ' || v_hospital_name || '.'
            );
        END IF;

        -- 3. Check for PENDING doctor request → cancel + notify
        SELECT dfr.request_id, dfr.doctor_id, d.first_name || ' ' || d.last_name
        INTO v_doctor_request_id, v_cancel_doctor_id, v_doctor_name
        FROM doctor_followup_requests dfr
        JOIN doctors d ON dfr.doctor_id = d.doctor_id
        WHERE dfr.patient_id = auth.uid()
          AND dfr.status = 'pending';

        IF v_doctor_request_id IS NOT NULL THEN
            UPDATE doctor_followup_requests
            SET status = 'canceled', reviewed_at = NOW()
            WHERE request_id = v_doctor_request_id;

            v_doctor_cancelled := true;

            INSERT INTO patient_notifications (patient_id, notification_type, message)
            VALUES (
                auth.uid(),
                'doctor_cancelation',
                'Your follow-up request to Dr. ' || v_doctor_name || ' has been automatically cancelled because you cancelled your hospital request to ' || v_hospital_name || '.'
            );

            INSERT INTO doctor_notifications (doctor_id, notification_type, title, message)
            VALUES (
                v_cancel_doctor_id,
                'request_cancelled',
                'Follow-up Request Cancelled',
                'A patient has cancelled their follow-up request because they left ' || v_hospital_name || '.'
            );
        END IF;

        -- 4. Remove hospital assignment
        UPDATE patients
        SET assigned_hospital_id = NULL
        WHERE id = auth.uid();

        -- 5. RETURN
        RETURN json_build_object(
            'success', true,
            'message', 'Hospital request cancelled',
            'doctor_request_cancelled', v_doctor_cancelled,
            'doctor_unassigned', v_doctor_unassigned,
            'cancelled_doctor_name', COALESCE(v_assigned_doctor_name, v_doctor_name),
            'new_state', 'no_hospital'
        );

    -- CANCEL DOCTOR REQUEST
    ELSE
        SELECT dfr.doctor_id, d.first_name || ' ' || d.last_name
        INTO v_cancel_doctor_id, v_doctor_name
        FROM doctor_followup_requests dfr
        JOIN doctors d ON dfr.doctor_id = d.doctor_id
        WHERE dfr.request_id = p_request_id;

        UPDATE doctor_followup_requests
        SET status = 'canceled', reviewed_at = NOW()
        WHERE request_id = p_request_id;

        INSERT INTO patient_notifications (patient_id, notification_type, message)
        VALUES (
            auth.uid(),
            'doctor_cancelation',
            'Your follow-up request to Dr. ' || COALESCE(v_doctor_name, 'your doctor') || ' has been cancelled.'
        );

        INSERT INTO doctor_notifications (doctor_id, notification_type, title, message)
        VALUES (
            v_cancel_doctor_id,
            'request_cancelled',
            'Follow-up Request Cancelled',
            'A patient has cancelled their follow-up request.'
        );

        RETURN json_build_object(
            'success', true,
            'message', 'Doctor request cancelled',
            'new_state', 'hospital_assigned'
        );
    END IF;

END;
$function$;