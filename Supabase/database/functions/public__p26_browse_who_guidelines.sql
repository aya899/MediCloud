-- =============================================================================
-- Function: public.p26_browse_who_guidelines
-- =============================================================================

CREATE OR REPLACE FUNCTION public.p26_browse_who_guidelines()
 RETURNS TABLE(guidelines_json json)
 LANGUAGE plpgsql
AS $function$
BEGIN
    RETURN QUERY
    SELECT json_agg(guideline_item)
    FROM (
        SELECT * -- جلب كل الأعمدة المتاحة لتفادي أخطاء الـ Schema
        FROM public.clinical_guidelines
        WHERE organization = 'who'
    ) guideline_item;
END;
$function$;