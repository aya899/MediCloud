-- =============================================================================
-- Function: public.review_hospital_request
-- =============================================================================

CREATE OR REPLACE FUNCTION public.review_hospital_request(p_request_id uuid, p_decision text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_hospital_id TEXT;
    v_request RECORD;
    v_patient_name TEXT;
BEGIN
    IF p_decision NOT IN ('approved', 'rejected') THEN
        RETURN json_build_object('success', false, 'error', 'Decision must be approved or rejected');
    END IF;

    -- Correct hospital auth pattern
    SELECT hospital_id INTO v_hospital_id
    FROM hospitals
    WHERE auth_id = auth.uid();

    IF v_hospital_id IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Hospital not found');
    END IF;

    SELECT hjr.request_id, hjr.patient_id, hjr.hospital_id, hjr.status
    INTO v_request
    FROM hospital_join_requests hjr
    WHERE hjr.request_id = p_request_id;

    IF v_request.request_id IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Request not found');
    END IF;

    -- Ownership check
    IF v_request.hospital_id != v_hospital_id THEN
        RETURN json_build_object('success', false, 'error', 'Request does not belong to this hospital');
    END IF;

    IF v_request.status != 'pending' THEN
        RETURN json_build_object('success', false, 'error', 'Request already ' || v_request.status);
    END IF;

    -- Update triggers on_hospital_approved() which handles patient notification
    UPDATE hospital_join_requests
    SET status = p_decision,
        reviewed_at = NOW()
    WHERE request_id = p_request_id;

    SELECT first_name || ' ' || last_name INTO v_patient_name
    FROM patients
    WHERE id = v_request.patient_id;

    RETURN json_build_object(
        'success', true,
        'message', 'Request ' || p_decision,
        'patient_name', v_patient_name,
        'decision', p_decision
    );
END;
$function$;