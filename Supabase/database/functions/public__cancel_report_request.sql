-- =============================================================================
-- Function: public.cancel_report_request
-- =============================================================================

CREATE OR REPLACE FUNCTION public.cancel_report_request(p_request_id integer)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_patient_id UUID;
    v_request RECORD;
    v_patient_name TEXT;
    v_hospital_name TEXT;
BEGIN
    v_patient_id := auth.uid();

    -- Find and validate
    SELECT request_id, patient_id, hospital_id, status, requester_type, doctor_id
    INTO v_request
    FROM medical_report_requests
    WHERE request_id = p_request_id;

    IF v_request.request_id IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Request not found');
    END IF;

    IF v_request.patient_id != v_patient_id THEN
        RETURN json_build_object('success', false, 'error', 'Unauthorized');
    END IF;

    IF v_request.status != 'pending' THEN
        RETURN json_build_object(
            'success', false,
            'error', 'Only pending requests can be cancelled. Current status: ' || v_request.status
        );
    END IF;

    -- Patient can only cancel their own requests
    IF v_request.requester_type = 'doctor' THEN
        RETURN json_build_object(
            'success', false,
            'error', 'This report was requested by your doctor. Please contact your doctor to cancel it.'
        );
    END IF;

    -- Get names
    SELECT first_name || ' ' || last_name INTO v_patient_name
    FROM patients WHERE id = v_patient_id;

    SELECT name INTO v_hospital_name
    FROM hospitals WHERE hospital_id = v_request.hospital_id;

    -- Cancel
    UPDATE medical_report_requests
    SET status = 'cancelled'
    WHERE request_id = p_request_id;

    -- Notify patient
    INSERT INTO patient_notifications (patient_id, notification_type, message)
    VALUES (
        v_patient_id,
        'report_request',
        'Your medical report request to ' || COALESCE(v_hospital_name, 'the hospital') || ' has been cancelled.'
    );

    -- Notify hospital
    INSERT INTO hospital_notifications (hospital_id, notification_type, title, message)
    VALUES (
        v_request.hospital_id,
        'report_request_cancelled',
        'Report Request Cancelled',
        'Patient ' || COALESCE(v_patient_name, 'Unknown') || ' has cancelled their medical report request.'
    );

    RETURN json_build_object('success', true, 'message', 'Report request cancelled');
END;
$function$;