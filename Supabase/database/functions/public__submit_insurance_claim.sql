-- =============================================================================
-- Function: public.submit_insurance_claim
-- =============================================================================

CREATE OR REPLACE FUNCTION public.submit_insurance_claim(p_procedure_name text, p_estimated_cost numeric)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_patient_id UUID;
    v_patient_name TEXT;
    v_hospital_id TEXT;
    v_has_insurance BOOLEAN;
    v_claim_id UUID;
BEGIN
    v_patient_id := auth.uid();

    -- Get patient info
    SELECT first_name || ' ' || last_name, assigned_hospital_id
    INTO v_patient_name, v_hospital_id
    FROM patients
    WHERE id = v_patient_id;

    IF v_patient_name IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Patient not found');
    END IF;

    IF v_hospital_id IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'You must be assigned to a hospital to submit claims');
    END IF;

    -- Check active insurance
    SELECT EXISTS (
        SELECT 1 FROM patient_insurance_coverage
        WHERE patient_id = v_patient_id AND is_active = true
    ) INTO v_has_insurance;

    IF NOT v_has_insurance THEN
        RETURN json_build_object('success', false, 'error', 'No active insurance coverage');
    END IF;

    IF p_procedure_name IS NULL OR trim(p_procedure_name) = '' THEN
        RETURN json_build_object('success', false, 'error', 'Procedure name is required');
    END IF;

    IF p_estimated_cost IS NULL OR p_estimated_cost <= 0 THEN
        RETURN json_build_object('success', false, 'error', 'Valid estimated cost is required');
    END IF;

    -- Create claim
    INSERT INTO insurance_claims (patient_id, procedure_name, estimated_cost, approval_status)
    VALUES (v_patient_id, p_procedure_name, p_estimated_cost, 'pending')
    RETURNING claim_id INTO v_claim_id;

    -- Notify patient
    BEGIN
        INSERT INTO patient_notifications (patient_id, notification_type, message)
        VALUES (
            v_patient_id,
            'insurance_claim',
            'Your insurance claim for "' || p_procedure_name || '" (estimated: ' || p_estimated_cost || ' EGP) has been submitted.'
        );
    EXCEPTION WHEN OTHERS THEN NULL;
    END;

    -- Notify hospital
    BEGIN
        INSERT INTO hospital_notifications (hospital_id, notification_type, title, message)
        VALUES (
            v_hospital_id,
            'insurance_claim',
            'New Insurance Claim',
            'Patient ' || v_patient_name || ' submitted an insurance claim for "' || p_procedure_name || '" (estimated: ' || p_estimated_cost || ' EGP).'
        );
    EXCEPTION WHEN OTHERS THEN NULL;
    END;

    RETURN json_build_object(
        'success', true,
        'message', 'Claim submitted successfully',
        'claim_id', v_claim_id,
        'status', 'pending'
    );
END;
$function$;