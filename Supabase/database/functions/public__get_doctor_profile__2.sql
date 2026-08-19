-- =============================================================================
-- Function: public.get_doctor_profile
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_doctor_profile(p_doctor_id text)
 RETURNS TABLE(full_name text, specialization text, hospital_name text, syndicate_number text, years_of_experience integer, gender_text text)
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    v_doctor_uuid UUID;
BEGIN
    v_doctor_uuid := p_doctor_id::UUID;

    RETURN QUERY
    SELECT 
        (d.first_name || ' ' || d.last_name)::TEXT,
        COALESCE(s.specialization, 'General Practitioner')::TEXT,
        COALESCE(h.name, 'Not Assigned')::TEXT,
        d.syndicate_number::TEXT,
        COALESCE(s.years_of_experience, 0),
        d.gender::TEXT
    FROM 
        public.doctors d
    LEFT JOIN 
        public.syndicate_doctors_list s ON d.syndicate_number = s.syndicate_number
    LEFT JOIN 
        public.hospitals h ON d.hospital_id = h.hospital_id
    WHERE 
        d.doctor_id = v_doctor_uuid;
END;
$function$;