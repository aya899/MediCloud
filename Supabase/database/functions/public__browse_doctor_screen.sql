-- =============================================================================
-- Function: public.browse_doctor_screen
-- =============================================================================

CREATE OR REPLACE FUNCTION public.browse_doctor_screen(p_hospital_id text)
 RETURNS TABLE(d_id uuid, doctor_full_name text, specialization text, gender_text text, years_of_experience integer)
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
BEGIN
    RETURN QUERY
    SELECT 
        d.doctor_id,
        (d.first_name || ' ' || d.last_name)::TEXT,
        COALESCE(s.specialization, 'General Practitioner')::TEXT, 
        d.gender::TEXT, 
        COALESCE(s.years_of_experience, 0)
    FROM 
        public.doctors d
    LEFT JOIN 
        public.syndicate_doctors_list s ON d.syndicate_number = s.syndicate_number
    WHERE 
        d.hospital_id = p_hospital_id;
END;
$function$;