-- =============================================================================
-- Function: public.get_hospital_doctor_profile
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_hospital_doctor_profile(p_doctor_id uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_hospital_id TEXT;
    v_auth_uid UUID;
    v_result JSON;
BEGIN
    v_auth_uid := auth.uid();

    SELECT hospital_id INTO v_hospital_id
    FROM hospitals WHERE auth_id = v_auth_uid;

    -- TEMPORARY DEBUG — remove after fixing
    IF v_hospital_id IS NULL THEN
        RETURN json_build_object(
            'success', false, 
            'error', 'Hospital not found',
            'debug_auth_uid', v_auth_uid,
            'debug_hospital_count', (SELECT count(*) FROM hospitals WHERE auth_id IS NOT NULL),
            'debug_all_auth_ids', (
                SELECT COALESCE(json_agg(json_build_object(
                    'hospital_id', hospital_id,
                    'auth_id', auth_id
                )), '[]'::json)
                FROM hospitals
            )
        );
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM doctors
        WHERE doctor_id = p_doctor_id AND hospital_id = v_hospital_id
    ) THEN
        RETURN json_build_object('success', false, 'error', 'Doctor not found in your hospital');
    END IF;

    SELECT json_build_object(
        'doctor_id', d.doctor_id,
        'first_name', d.first_name,
        'last_name', d.last_name,
        'full_name', 'Dr. ' || d.first_name || ' ' || d.last_name,
        'email', p.email,
        'phone_number', d.phone_number,
        'gender', d.gender,
        'birth_date', d.birth_date,
        'photo_url', d.photo_url,
        'bio', d.bio,
        'status', d.status,
        'syndicate_number', d.syndicate_number,
        'specialization', sdl.specialization,
        'years_of_experience', sdl.years_of_experience,
        'performance_score', sdl.performance_score,
        'working_days', d.working_days,
        'working_hours_start', d.working_hours_start,
        'working_hours_end', d.working_hours_end,
        'patient_count', (
            SELECT count(*)::int FROM patients
            WHERE assigned_doctor_id = d.doctor_id
              AND assigned_hospital_id = v_hospital_id
        )
    )
    INTO v_result
    FROM doctors d
    LEFT JOIN profiles p ON d.doctor_id = p.id
    LEFT JOIN syndicate_doctors_list sdl ON d.syndicate_number = sdl.syndicate_number
    WHERE d.doctor_id = p_doctor_id;

    RETURN json_build_object(
        'success', true,
        'doctor', v_result
    );
END;
$function$;