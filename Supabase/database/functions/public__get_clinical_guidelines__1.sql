-- =============================================================================
-- Function: public.get_clinical_guidelines
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_clinical_guidelines()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_role TEXT;
    v_result JSON;
BEGIN
    SELECT role INTO v_role
    FROM profiles
    WHERE id = auth.uid();

    SELECT COALESCE(json_agg(json_build_object(
        'id', cg.id,
        'organization', cg.organization,
        'title', cg.title,
        'condition_name', cg.condition_name,
        'protocol_summary', cg.protocol_summary,
        'category', cg.category,
        'content_url', cg.content_url,
        'version', cg.version,
        'updated_at', cg.updated_at
    ) ORDER BY cg.updated_at DESC NULLS LAST, cg.created_at DESC), '[]'::json)
    INTO v_result
    FROM clinical_guidelines cg
    WHERE cg.target_audience IN (
        CASE 
            WHEN v_role = 'Patient' THEN 'patient'
            ELSE 'doctor'
        END,
        'both'
    );

    RETURN json_build_object(
        'success', true,
        'guidelines', v_result
    );
END;
$function$;