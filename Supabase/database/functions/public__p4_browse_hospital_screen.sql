-- =============================================================================
-- Function: public.p4_browse_hospital_screen
-- =============================================================================

CREATE OR REPLACE FUNCTION public.p4_browse_hospital_screen()
 RETURNS TABLE(hospital_data json)
 LANGUAGE plpgsql
AS $function$
BEGIN
    RETURN QUERY
    SELECT json_agg(hospitals_list)
    FROM (
        SELECT 
            h.hospital_id, 
            h.name AS hospital_name, 
            h.city, 
            h.address,
            h.phone,
            h.email,
            ip.name AS insurance_provider -- ربط المستشفى بموفر التأمين الخاص بها
        FROM public.hospitals h
        LEFT JOIN public.insurance_providers ip ON h.org_id = ip.id
    ) hospitals_list;
END;
$function$;