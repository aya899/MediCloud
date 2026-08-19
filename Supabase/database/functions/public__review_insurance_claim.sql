-- =============================================================================
-- Function: public.review_insurance_claim
-- =============================================================================

CREATE OR REPLACE FUNCTION public.review_insurance_claim(p_claim_id uuid, p_decision text, p_reason text DEFAULT NULL::text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_hospital_id TEXT;
    v_claim RECORD;
    v_patient_hospital TEXT;
    v_patient_name TEXT;
BEGIN
    -- Validate decision
    IF p_decision NOT IN ('approved', 'rejected') THEN
        RETURN json_build_object('success', false, 'error', 'Decision must be approved or rejected');
    END IF;

    -- Require reason for rejection
    IF p_decision = 'rejected' AND (p_reason IS NULL OR trim(p_reason) = '') THEN
        RETURN json_build_object('success', false, 'error', 'Rejection reason is required');
    END IF;

    -- Hospital auth
    SELECT hospital_id INTO v_hospital_id
    FROM hospitals
    WHERE auth_id = auth.uid();

    IF v_hospital_id IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Hospital not found');
    END IF;

    -- Get claim
    SELECT ic.claim_id, ic.patient_id, ic.approval_status, ic.procedure_name, ic.estimated_cost
    INTO v_claim
    FROM insurance_claims ic
    WHERE ic.claim_id = p_claim_id;

    IF v_claim.claim_id IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Claim not found');
    END IF;

    -- Verify this patient belongs to this hospital
    SELECT p.assigned_hospital_id, p.first_name || ' ' || p.last_name
    INTO v_patient_hospital, v_patient_name
    FROM patients p
    WHERE p.id = v_claim.patient_id;

    IF v_patient_hospital != v_hospital_id THEN
        RETURN json_build_object('success', false, 'error', 'This claim does not belong to your hospital');
    END IF;

    -- Only pending claims can be reviewed
    IF v_claim.approval_status != 'pending' THEN
        RETURN json_build_object('success', false, 'error', 'Claim already ' || v_claim.approval_status);
    END IF;

    -- Update claim
    UPDATE insurance_claims
    SET approval_status = p_decision,
        reason_code = p_reason
    WHERE claim_id = p_claim_id;

    -- Notify patient
    BEGIN
        INSERT INTO patient_notifications (patient_id, notification_type, message)
        VALUES (
            v_claim.patient_id,
            'insurance_claim_reviewed',
            CASE
                WHEN p_decision = 'approved' THEN
                    'Your insurance claim for "' || v_claim.procedure_name || '" (' || v_claim.estimated_cost || ' EGP) has been approved!'
                ELSE
                    'Your insurance claim for "' || v_claim.procedure_name || '" has been rejected. Reason: ' || p_reason
            END
        );
    EXCEPTION WHEN OTHERS THEN NULL;
    END;

    RETURN json_build_object(
        'success', true,
        'message', 'Claim ' || p_decision,
        'claim_id', p_claim_id,
        'patient_name', v_patient_name,
        'decision', p_decision
    );
END;
$function$;