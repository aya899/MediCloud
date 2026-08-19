-- =============================================================================
-- Function: public.p24_browse_ethical_guidelines
-- =============================================================================

CREATE OR REPLACE FUNCTION public.p24_browse_ethical_guidelines()
 RETURNS TABLE(guidelines_json json)
 LANGUAGE plpgsql
AS $function$
BEGIN
    RETURN QUERY
    SELECT json_agg(guideline_item)
    FROM (
        SELECT * -- هنا بنقول للسيستم هات كل اللي موجود عندك أياً كانت الأسماء
        FROM public.clinical_guidelines
        WHERE organization = 'doctors_syndicate'
    ) guideline_item;
END;
$function$;