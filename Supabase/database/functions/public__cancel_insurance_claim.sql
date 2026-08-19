-- =============================================================================
-- Function: public.cancel_insurance_claim
-- =============================================================================

CREATE OR REPLACE FUNCTION public.cancel_insurance_claim(p_claim_id uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_patient_id UUID;
    v_claim RECORD;
BEGIN
    v_patient_id := auth.uid();

    -- Get claim and verify ownership
    SELECT claim_id, approval_status, procedure_name
    INTO v_claim
    FROM insurance_claims
    WHERE claim_id = p_claim_id
      AND patient_id = v_patient_id;

    IF v_claim IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Claim not found');
    END IF;

    -- Only pending claims can be cancelled
    IF v_claim.approval_status != 'pending' THEN
        RETURN json_build_object(
            'success', false,
            'error', 'Only pending claims can be cancelled. Current status: ' || v_claim.approval_status
        );
    END IF;

    DELETE FROM insurance_claims
    WHERE claim_id = p_claim_id
      AND patient_id = v_patient_id;

    -- Notify patient
    BEGIN
        INSERT INTO patient_notifications (patient_id, notification_type, message)
        VALUES (
            v_patient_id,
            'insurance_claim',
            'Your insurance claim for "' || v_claim.procedure_name || '" has been cancelled.'
        );
    EXCEPTION WHEN OTHERS THEN NULL;
    END;

    RETURN json_build_object(
        'success', true,
        'message', 'Claim cancelled successfully'
    );
END;
$function$;