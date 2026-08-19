-- =============================================================================
-- Function: public.p25_browse_clinical_guidelines
-- =============================================================================

CREATE OR REPLACE FUNCTION public.p25_browse_clinical_guidelines()
 RETURNS TABLE(guidelines_json json)
 LANGUAGE plpgsql
AS $function$
BEGIN
    RETURN QUERY
    SELECT json_agg(guideline_item)
    FROM (
        SELECT * -- استخدام النجمة لتجنب أخطاء أسماء الأعمدة (title, content, etc.)
        FROM public.clinical_guidelines
        WHERE organization = 'ministry_of_health'
    ) guideline_item;
END;
$function$;