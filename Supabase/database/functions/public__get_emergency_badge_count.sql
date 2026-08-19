-- =============================================================================
-- Function: public.get_emergency_badge_count
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_emergency_badge_count()
 RETURNS TABLE(success boolean, "totalActive" integer)
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
BEGIN
    RETURN QUERY 
    SELECT true, COUNT(*)::INT 
    FROM public.doctor_emergency_dashboard;
END;
$function$;