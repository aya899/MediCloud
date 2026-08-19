-- =============================================================================
-- Function: public.retrieve_patient_insurance_coverage
-- =============================================================================

CREATE OR REPLACE FUNCTION public.retrieve_patient_insurance_coverage(target_patient_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    _patient_name text;
    _provider_name text;
    _policy_num text;
    _is_insured boolean;
    _result_json jsonb;
BEGIN
    -- بنجيب بيانات المريض واسم الشركة (لو موجودة)
    SELECT 
        p.first_name || ' ' || p.last_name,
        prov.name,
        p.policy_number
    INTO 
        _patient_name, _provider_name, _policy_num
    FROM public.patients p
    LEFT JOIN public.insurance_providers prov ON p.insurance_provider_id = prov.id
    WHERE p.id = target_patient_id;

    -- لو المريض مش موجود أصلاً
    IF _patient_name IS NULL THEN
        RETURN jsonb_build_object('status', 'error', 'message', 'Patient not found');
    END IF;

    -- تحديد هل هو مؤمن عليه أم لا
    IF _provider_name IS NOT NULL AND _policy_num IS NOT NULL THEN
        _is_insured := true;
    ELSE
        _is_insured := false;
    END IF;

    -- بناء التقرير النهائي (على قد البيانات المتاحة)
    _result_json := jsonb_build_object(
        'patient_name', _patient_name,
        'coverage_status', CASE WHEN _is_insured THEN 'Active' ELSE 'Not Insured' END,
        'insurance_details', CASE 
            WHEN _is_insured THEN jsonb_build_object(
                'provider_name', _provider_name,
                'policy_number', _policy_num,
                'payment_type', 'Insurance'
            )
            ELSE jsonb_build_object(
                'payment_type', 'Cash / Out of Pocket'
            )
        END
    );

    RETURN _result_json;
END;
$function$;