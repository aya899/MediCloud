-- =============================================================================
-- Function: public.get_my_insurance_claims
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_my_insurance_claims()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_patient_id UUID;
    v_claims JSON;
    v_summary JSON;
BEGIN
    v_patient_id := auth.uid();

    -- Get all claims
    SELECT COALESCE(json_agg(json_build_object(
        'claim_id', ic.claim_id,
        'procedure_name', ic.procedure_name,
        'estimated_cost', ic.estimated_cost,
        'approval_status', ic.approval_status,
        'created_at', ic.created_at
    ) ORDER BY ic.created_at DESC), '[]'::json)
    INTO v_claims
    FROM insurance_claims ic
    WHERE ic.patient_id = v_patient_id;

    -- Summary counts
    SELECT json_build_object(
        'total', count(*)::int,
        'pending', count(*) FILTER (WHERE approval_status = 'pending')::int,
        'approved', count(*) FILTER (WHERE approval_status = 'approved')::int,
        'rejected', count(*) FILTER (WHERE approval_status = 'rejected')::int
    )
    INTO v_summary
    FROM insurance_claims
    WHERE patient_id = v_patient_id;

    RETURN json_build_object(
        'success', true,
        'claims', v_claims,
        'summary', v_summary
    );
END;
$function$;