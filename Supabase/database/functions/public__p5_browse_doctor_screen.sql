-- =============================================================================
-- Function: public.p5_browse_doctor_screen
-- =============================================================================

CREATE OR REPLACE FUNCTION public.p5_browse_doctor_screen(h_id text)
 RETURNS TABLE(doctors_json json)
 LANGUAGE plpgsql
AS $function$
BEGIN
    RETURN QUERY
    SELECT json_agg(doctors_list)
    FROM (
        SELECT 
            d.doctor_id,
            (d.first_name || ' ' || d.last_name) AS doctor_name,
            s.specialization,
            s.years_of_experience,
            s.performance_score,
            d.hospital_id
        FROM public.doctors d
        JOIN public.syndicate_doctors_list s ON d.syndicate_number = s.syndicate_number
        WHERE d.hospital_id = h_id AND d.status = 'active'
    ) doctors_list;
END;
$function$;