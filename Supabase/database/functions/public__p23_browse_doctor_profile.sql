-- =============================================================================
-- Function: public.p23_browse_doctor_profile
-- =============================================================================

CREATE OR REPLACE FUNCTION public.p23_browse_doctor_profile(d_id uuid)
 RETURNS TABLE(doctor_profile_json json)
 LANGUAGE plpgsql
AS $function$
BEGIN
    RETURN QUERY
    SELECT json_build_object(
        'personal_details', json_build_object(
            'full_name', (d.first_name || ' ' || d.last_name),
            'email', pr.email,
            'phone', d.phone_number,
            'birth_date', d.birth_date,
            'gender', d.gender::TEXT
        ),
        'professional_credentials', json_build_object(
            'syndicate_number', d.syndicate_number,
            'specialization', s.specialization,
            'years_of_experience', s.years_of_experience,
            'performance_score', s.performance_score,
            'status', d.status
        ),
        'hospital_affiliation', json_build_object(
            'hospital_id', h.hospital_id,
            'hospital_name', h.name,
            'address', h.address,
            'city', h.city
        ),
        'account_info', json_build_object(
            'created_at', d.created_at,
            'role', pr.role::TEXT
        )
    )
    FROM public.doctors d
    JOIN public.profiles pr ON d.doctor_id = pr.id
    LEFT JOIN public.syndicate_doctors_list s ON d.syndicate_number = s.syndicate_number
    LEFT JOIN public.hospitals h ON d.hospital_id = h.hospital_id
    WHERE d.doctor_id = d_id;
END;
$function$;