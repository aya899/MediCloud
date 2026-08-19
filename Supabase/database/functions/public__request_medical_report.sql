-- =============================================================================
-- Function: public.request_medical_report
-- =============================================================================

CREATE OR REPLACE FUNCTION public.request_medical_report(p_hospital_id text DEFAULT NULL::text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_patient_id UUID;
    v_hospital_id TEXT;
    v_existing_request RECORD;
    v_request_id INT;
    v_hospital_name TEXT;
    v_patient_name TEXT;
BEGIN
    v_patient_id := auth.uid();

    -- Use assigned hospital if not specified
    IF p_hospital_id IS NULL THEN
        SELECT assigned_hospital_id INTO v_hospital_id
        FROM patients WHERE id = v_patient_id;
    ELSE
        v_hospital_id := p_hospital_id;
    END IF;

    IF v_hospital_id IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'No hospital assigned. Join a hospital first.');
    END IF;

    -- Get hospital name
    SELECT name INTO v_hospital_name
    FROM hospitals WHERE hospital_id = v_hospital_id;

    IF v_hospital_name IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Hospital not found');
    END IF;

    -- Get patient name
    SELECT first_name || ' ' || last_name INTO v_patient_name
    FROM patients WHERE id = v_patient_id;

    -- Check for existing pending request to same hospital (from patient)
    SELECT request_id, status INTO v_existing_request
    FROM medical_report_requests
    WHERE patient_id = v_patient_id
      AND hospital_id = v_hospital_id
      AND requester_type = 'patient'
      AND status = 'pending';

    IF v_existing_request.request_id IS NOT NULL THEN
        RETURN json_build_object(
            'success', false,
            'error', 'You already have a pending report request to this hospital',
            'request_id', v_existing_request.request_id
        );
    END IF;

    -- Create request — doctor_id is NULL for patient requests
    INSERT INTO medical_report_requests (patient_id, hospital_id, status, requester_type, doctor_id)
    VALUES (v_patient_id, v_hospital_id, 'pending', 'patient', NULL)
    RETURNING request_id INTO v_request_id;

    -- Notify patient
    INSERT INTO patient_notifications (patient_id, notification_type, message)
    VALUES (
        v_patient_id,
        'report_request',
        'Your full medical report request has been submitted to ' || v_hospital_name || '.'
    );

    -- Notify hospital
    INSERT INTO hospital_notifications (hospital_id, notification_type, title, message)
    VALUES (
        v_hospital_id,
        'report_request',
        'New Medical Report Request',
        'Patient ' || COALESCE(v_patient_name, 'Unknown') || ' has requested their full medical report.'
    );

    RETURN json_build_object(
        'success', true,
        'message', 'Report request submitted',
        'request_id', v_request_id,
        'hospital_name', v_hospital_name,
        'status', 'pending',
        'requester', 'patient'
    );
END;
$function$;