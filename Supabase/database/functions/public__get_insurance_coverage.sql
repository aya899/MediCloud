-- =============================================================================
-- Function: public.get_insurance_coverage
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_insurance_coverage()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_patient_id UUID;
    v_result JSON;
BEGIN
    v_patient_id := auth.uid();

    SELECT json_build_object(
        'coverage_id', pic.coverage_id,
        'insurance_number', pic.insurance_number,
        'plan_type', pic.plan_type,
        'employment_category', pic.employment_category,
        'coverage_start_date', pic.coverage_start_date,
        'is_active', pic.is_active,
        'is_verified', pic.is_verified,
        'provider', json_build_object(
            'id', ip.id,
            'name', ip.name,
            'provider_code', ip.provider_code
        ),
        -- Show how many benefits are available
        'benefits_count', (
            SELECT count(*)::int FROM insurance_benefits
            WHERE provider_id = ip.id
        )
    )
    INTO v_result
    FROM patient_insurance_coverage pic
    LEFT JOIN insurance_providers ip ON pic.provider_id = ip.id
    WHERE pic.patient_id = v_patient_id
      AND pic.is_active = true;

    IF v_result IS NULL THEN
        RETURN json_build_object(
            'success', true,
            'has_insurance', false,
            'message', 'No active insurance coverage found'
        );
    END IF;

    RETURN json_build_object(
        'success', true,
        'has_insurance', true,
        'coverage', v_result
    );
END;
$function$;