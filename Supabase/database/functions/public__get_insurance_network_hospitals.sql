-- =============================================================================
-- Function: public.get_insurance_network_hospitals
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_insurance_network_hospitals(target_provider_id integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    _provider_name text;
    _hospitals_list jsonb;
    _result_json jsonb;
BEGIN
    -- 1. اسم شركة التأمين
    SELECT name INTO _provider_name 
    FROM public.insurance_providers 
    WHERE id = target_provider_id;

    IF _provider_name IS NULL THEN
        RETURN jsonb_build_object('status', 'error', 'message', 'Insurance Provider not found');
    END IF;

    -- 2. جلب قائمة المستشفيات (بدون عمود type)
    SELECT jsonb_agg(
        jsonb_build_object(
            'hospital_name', name,
            'city', city,
            'address', address
        )
    )
    INTO _hospitals_list
    FROM public.hospitals
    WHERE org_id = target_provider_id;

    -- 3. بناء التقرير
    _result_json := jsonb_build_object(
        'provider_name', _provider_name,
        'network_size', jsonb_array_length(COALESCE(_hospitals_list, '[]'::jsonb)),
        'hospitals', COALESCE(_hospitals_list, '[]'::jsonb)
    );

    RETURN _result_json;
END;
$function$;