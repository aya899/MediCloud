-- =============================================================================
-- Function: public.review_doctor_request
-- =============================================================================

CREATE OR REPLACE FUNCTION public.review_doctor_request(p_request_id uuid, p_decision text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE 
    v_doctor_id UUID;
    v_request RECORD;
    v_patient_name TEXT;
BEGIN 
    IF p_decision NOT IN ('approved', 'rejected') THEN
        RETURN json_build_object('success', false, 'error', 'Decision must be approved or rejected');
    END IF;

    SELECT doctor_id INTO v_doctor_id
    FROM doctors
    WHERE doctor_id = auth.uid();

    IF v_doctor_id IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Doctor not found');
    END IF;

    SELECT dfr.request_id, dfr.patient_id, dfr.doctor_id, dfr.status
    INTO v_request
    FROM doctor_followup_requests dfr
    WHERE dfr.request_id = p_request_id;

    IF v_request.request_id IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Request not found');
    END IF;

    -- Ownership check: request must belong to this doctor
    IF v_request.doctor_id != v_doctor_id THEN
        RETURN json_build_object('success', false, 'error', 'Request does not belong to this doctor');
    END IF;

    IF v_request.status != 'pending' THEN
        RETURN json_build_object('success', false, 'error', 'Request already ' || v_request.status);
    END IF;

    -- Update triggers on_doctor_approved() which handles patient notification
    UPDATE doctor_followup_requests
    SET status = p_decision,
        reviewed_at = NOW()
    WHERE request_id = p_request_id;

    SELECT first_name || ' ' || last_name INTO v_patient_name
    FROM patients WHERE id = v_request.patient_id;

    RETURN json_build_object(
        'success', true,
        'message', 'Request ' || p_decision,
        'patient_name', v_patient_name,
        'decision', p_decision
    );
END;
$function$;