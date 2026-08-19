-- =============================================================================
-- Function: public.get_available_doctors
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_available_doctors(p_hospital_id text DEFAULT NULL::text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
BEGIN
    RETURN (
        SELECT COALESCE(json_agg(json_build_object(
            'doctor_id', d.doctor_id,
            'name', d.first_name || ' ' || d.last_name,
            'gender', d.gender,
            'photo_url', d.photo_url,
            'bio', d.bio,
            'working_days', d.working_days,
            'working_hours', COALESCE(
                to_char(d.working_hours_start, 'HH12:MI AM') || ' - ' || 
                to_char(d.working_hours_end, 'HH12:MI AM'),
                'Not specified'
            ),
            'specialization', COALESCE(s.specialization, 'General'),
            'years_of_experience', COALESCE(s.years_of_experience, 0),
            'performance_score', s.performance_score,
            'hospital_id', d.hospital_id,
            'hospital_name', h.name
        ) ORDER BY d.first_name), '[]'::json)
        FROM doctors d
        LEFT JOIN syndicate_doctors_list s 
            ON d.syndicate_number = s.syndicate_number
        LEFT JOIN hospitals h
            ON d.hospital_id = h.hospital_id
        WHERE d.status = 'active'
            AND (p_hospital_id IS NULL OR d.hospital_id = p_hospital_id)
    );
END;
$function$;