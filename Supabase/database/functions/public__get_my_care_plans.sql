-- =============================================================================
-- Function: public.get_my_care_plans
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_my_care_plans()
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

    SELECT COALESCE(json_agg(json_build_object(
        'plan_id', cp.id,
        'doctor_name', COALESCE(d.first_name || ' ' || d.last_name, 'Unknown'),
        'doctor_photo', d.photo_url,
        'specialization', sd.specialization,
        'pdf_url', cp.pdf_url,
        -- 'status', cp.status,
        'created_at', cp.created_at
        -- 'updated_at', cp.updated_at
    ) ORDER BY cp.created_at DESC), '[]'::json)
    INTO v_result
    FROM care_plans cp
    LEFT JOIN doctors d ON cp.doctor_id = d.doctor_id
    LEFT JOIN syndicate_doctors_list sd ON d.syndicate_number = sd.syndicate_number
    WHERE cp.patient_id = v_patient_id;
    --   AND cp.status = 'active';

    RETURN json_build_object(
        'success', true,
        'care_plans', v_result,
        'total', (
            SELECT count(*)::int FROM care_plans
            WHERE patient_id = v_patient_id
            --   AND status = 'active'
        )
    );
END;
$function$;