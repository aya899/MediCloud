-- =============================================================================
-- Function: public.get_insurance_benefits
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_insurance_benefits()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_patient_id UUID;
    v_provider_id INT;
    v_result JSON;
BEGIN
    v_patient_id := auth.uid();

    -- Get patient's provider
    SELECT pic.provider_id INTO v_provider_id
    FROM patient_insurance_coverage pic
    WHERE pic.patient_id = v_patient_id
      AND pic.is_active = true;

    IF v_provider_id IS NULL THEN
        RETURN json_build_object(
            'success', false,
            'error', 'No active insurance coverage found'
        );
    END IF;

    SELECT COALESCE(json_agg(json_build_object(
        'benefit_id', ib.benefit_id,
        'benefit_name', ib.benefit_name,
        'benefit_category', ib.benefit_category,
        'coverage_percentage', ib.coverage_percentage,
        'max_coverage_amount', ib.max_coverage_amount,
        'annual_limit', ib.annual_limit,
        'requires_preauthorization', ib.requires_preauthorization
    ) ORDER BY ib.benefit_category, ib.benefit_name), '[]'::json)
    INTO v_result
    FROM insurance_benefits ib
    WHERE ib.provider_id = v_provider_id;

    RETURN json_build_object(
        'success', true,
        'benefits', v_result
    );
END;
$function$;