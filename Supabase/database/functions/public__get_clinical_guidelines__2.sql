-- =============================================================================
-- Function: public.get_clinical_guidelines
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_clinical_guidelines(p_organization text DEFAULT NULL::text, p_category text DEFAULT NULL::text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_result JSON;
    v_role TEXT;
BEGIN
    -- Auto-detect caller's role
    SELECT role::text INTO v_role
    FROM profiles
    WHERE id = auth.uid();

    SELECT COALESCE(json_agg(json_build_object(
        'id', cg.id,
        'title', cg.title,
        'category', cg.category,
        'condition_name', cg.condition_name,
        'protocol_summary', cg.protocol_summary,
        'target_vitals', cg.target_vitals,
        'content_url', cg.content_url,
        'version', cg.version,
        'organization', cg.organization,
        'target_audience', cg.target_audience,
        'updated_at', cg.updated_at
    ) ORDER BY cg.condition_name, cg.title), '[]'::json)
    INTO v_result
    FROM clinical_guidelines cg
    WHERE (p_organization IS NULL OR cg.organization = p_organization)
      AND (p_category IS NULL OR cg.category = p_category)
      AND (
          cg.target_audience = 'both'
          OR (v_role = 'Patient' AND cg.target_audience = 'patient')
          OR (v_role = 'Doctor' AND cg.target_audience = 'doctor')
          OR (v_role = 'Hospital' AND cg.target_audience IN ('doctor', 'both'))
      );

    RETURN json_build_object(
        'success', true,
        'guidelines', v_result,
        'total', (
            SELECT count(*)::int FROM clinical_guidelines
            WHERE (p_organization IS NULL OR organization = p_organization)
              AND (p_category IS NULL OR category = p_category)
              AND (
                  target_audience = 'both'
                  OR (v_role = 'Patient' AND target_audience = 'patient')
                  OR (v_role = 'Doctor' AND target_audience = 'doctor')
                  OR (v_role = 'Hospital' AND target_audience IN ('doctor', 'both'))
              )
        )
    );
END;
$function$;