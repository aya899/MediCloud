-- =============================================================================
-- Function: public.simulate_gahi_insurance_sync
-- =============================================================================

CREATE OR REPLACE FUNCTION public.simulate_gahi_insurance_sync(p_sync_type text, p_provider_name text DEFAULT NULL::text, p_provider_code text DEFAULT NULL::text, p_provider_id integer DEFAULT NULL::integer, p_benefit_name text DEFAULT NULL::text, p_benefit_category text DEFAULT NULL::text, p_coverage_percentage numeric DEFAULT NULL::numeric, p_max_coverage_amount numeric DEFAULT NULL::numeric, p_annual_limit numeric DEFAULT NULL::numeric, p_requires_preauthorization boolean DEFAULT false, p_external_id text DEFAULT NULL::text, p_patient_id uuid DEFAULT NULL::uuid, p_insurance_number text DEFAULT NULL::text, p_plan_type text DEFAULT 'standard'::text, p_employment_category text DEFAULT 'government_employee'::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_id INT;
    v_action TEXT;
BEGIN
    -- SYNC PROVIDER
    IF p_sync_type = 'provider' THEN
        SELECT id INTO v_id
        FROM insurance_providers
        WHERE provider_code = p_provider_code;

        IF v_id IS NOT NULL THEN
            UPDATE insurance_providers
            SET name = p_provider_name
            WHERE id = v_id;
            v_action := 'updated';
        ELSE
            INSERT INTO insurance_providers (name, provider_code, is_active)
            VALUES (p_provider_name, p_provider_code, true)
            RETURNING id INTO v_id;
            v_action := 'created';
        END IF;

        RETURN jsonb_build_object('success', true, 'action', v_action, 'provider_id', v_id);

    -- SYNC BENEFIT
    ELSIF p_sync_type = 'benefit' THEN
        IF p_provider_id IS NULL THEN
            RETURN jsonb_build_object('success', false, 'error', 'provider_id is required for benefit sync');
        END IF;

        SELECT benefit_id INTO v_id
        FROM insurance_benefits
        WHERE external_id = p_external_id;

        IF v_id IS NOT NULL THEN
            UPDATE insurance_benefits
            SET benefit_name = p_benefit_name,
                benefit_category = p_benefit_category,
                coverage_percentage = p_coverage_percentage,
                max_coverage_amount = p_max_coverage_amount,
                annual_limit = p_annual_limit,
                requires_preauthorization = p_requires_preauthorization
            WHERE benefit_id = v_id;
            v_action := 'updated';
        ELSE
            INSERT INTO insurance_benefits (
                provider_id, benefit_name, benefit_category,
                coverage_percentage, max_coverage_amount, annual_limit,
                requires_preauthorization, external_id
            )
            VALUES (
                p_provider_id, p_benefit_name, p_benefit_category,
                p_coverage_percentage, p_max_coverage_amount, p_annual_limit,
                p_requires_preauthorization, p_external_id
            )
            RETURNING benefit_id INTO v_id;
            v_action := 'created';
        END IF;

        INSERT INTO content_sync_log (source_organization, content_type, action, content_id, external_reference_id)
        VALUES ('GAHI', 'benefit', v_action, v_id, p_external_id);

        RETURN jsonb_build_object('success', true, 'action', v_action, 'benefit_id', v_id);

    -- SYNC PATIENT COVERAGE
    ELSIF p_sync_type = 'patient_coverage' THEN
        IF p_patient_id IS NULL OR p_provider_id IS NULL THEN
            RETURN jsonb_build_object('success', false, 'error', 'patient_id and provider_id are required');
        END IF;

        -- Check if patient already has coverage
        SELECT coverage_id INTO v_id
        FROM patient_insurance_coverage
        WHERE patient_id = p_patient_id;

        IF v_id IS NOT NULL THEN
            RETURN jsonb_build_object('success', false, 'error', 'Patient already has insurance coverage', 'coverage_id', v_id);
        END IF;

        INSERT INTO patient_insurance_coverage (
            patient_id, provider_id, insurance_number,
            plan_type, employment_category, is_active, is_verified
        )
        VALUES (
            p_patient_id, p_provider_id, p_insurance_number,
            p_plan_type, p_employment_category, true, true
        )
        RETURNING coverage_id INTO v_id;

        -- Update patient's insurance verified flag
        UPDATE patients
        SET is_insurance_verified = true,
            insurance_provider_id = p_provider_id
        WHERE id = p_patient_id;

        RETURN jsonb_build_object('success', true, 'action', 'created', 'coverage_id', v_id);

    ELSE
        RETURN jsonb_build_object('success', false, 'error', 'Invalid sync_type. Valid: provider, benefit, patient_coverage');
    END IF;
END;
$function$;