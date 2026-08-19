-- =============================================================================
-- Function: public.get_ethical_guidelines
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_ethical_guidelines()
 RETURNS TABLE(guideline_id integer, guideline_title text, guideline_description text, guideline_category text)
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
BEGIN
    RETURN QUERY
    SELECT 
        id,
        title,
        description,
        category
    FROM 
        public.ethical_guidelines
    ORDER BY 
        id ASC;
END;
$function$;