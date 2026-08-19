-- =============================================================================
-- Function: public.get_patient_insurance_coverage
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_patient_insurance_coverage(target_patient_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    _provider_name text;
    _policy_num text;
    _result_json jsonb;
BEGIN
    -- بنجيب اسم الشركة ورقم البوليصة بس (الأعمدة المتاحة حالياً)
    SELECT 
        prov.name,
        p.policy_number
    INTO 
        _provider_name, _policy_num
    FROM public.patients p
    LEFT JOIN public.insurance_providers prov ON p.insurance_provider_id = prov.id
    WHERE p.id = target_patient_id;

    -- لو مفيش شركة تأمين مربوطة
    IF _provider_name IS NULL THEN
        RETURN jsonb_build_object(
            'status', 'UNINSURED',
            'message', 'No insurance provider linked to this patient.'
        );
    END IF;

    -- بناء التقرير البسيط
    _result_json := jsonb_build_object(
        'status', 'INSURED',
        'policy_info', jsonb_build_object(
            'policy_number', COALESCE(_policy_num, 'Not Provided'),
            'provider_name', _provider_name
        )
    );

    RETURN _result_json;
END;
$function$;