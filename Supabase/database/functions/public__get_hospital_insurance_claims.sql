-- =============================================================================
-- Function: public.get_hospital_insurance_claims
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_hospital_insurance_claims(p_status text DEFAULT NULL::text, p_limit integer DEFAULT 20, p_offset integer DEFAULT 0)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_hospital_id TEXT;
    v_claims JSON;
    v_total INT;
BEGIN
    -- Hospital auth
    SELECT hospital_id INTO v_hospital_id
    FROM hospitals
    WHERE auth_id = auth.uid();

    IF v_hospital_id IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Hospital not found');
    END IF;

    -- Count total
    SELECT COUNT(*)
    INTO v_total
    FROM insurance_claims ic
    JOIN patients p ON ic.patient_id = p.id
    WHERE p.assigned_hospital_id = v_hospital_id
      AND (p_status IS NULL OR ic.approval_status::text = p_status);

    -- Get claims
    SELECT COALESCE(json_agg(json_build_object(
        'claim_id', ic.claim_id,
        'patient_id', ic.patient_id,
        'patient_name', p.first_name || ' ' || p.last_name,
        'patient_photo', p.photo_url,
        'procedure_name', ic.procedure_name,
        'estimated_cost', ic.estimated_cost,
        'approval_status', ic.approval_status,
        'reason_code', ic.Reason_code,
        'created_at', ic.created_at,
        'insurance_number', pic.insurance_number,
        'plan_type', pic.plan_type
    ) ORDER BY 
        CASE WHEN ic.approval_status = 'pending' THEN 0 ELSE 1 END,
        ic.created_at DESC
    ), '[]'::json)
    INTO v_claims
    FROM insurance_claims ic
    JOIN patients p ON ic.patient_id = p.id
    LEFT JOIN patient_insurance_coverage pic ON p.id = pic.patient_id
    WHERE p.assigned_hospital_id = v_hospital_id
      AND (p_status IS NULL OR ic.approval_status::text = p_status)
    LIMIT p_limit
    OFFSET p_offset;

    RETURN json_build_object(
        'success', true,
        'claims', v_claims,
        'total', v_total,
        'summary', (
            SELECT json_build_object(
                'pending', COUNT(*) FILTER (WHERE ic2.approval_status = 'pending')::int,
                'approved', COUNT(*) FILTER (WHERE ic2.approval_status = 'approved')::int,
                'rejected', COUNT(*) FILTER (WHERE ic2.approval_status = 'rejected')::int
            )
            FROM insurance_claims ic2
            JOIN patients p2 ON ic2.patient_id = p2.id
            WHERE p2.assigned_hospital_id = v_hospital_id
        )
    );
END;
$function$;