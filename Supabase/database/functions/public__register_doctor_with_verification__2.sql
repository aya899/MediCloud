-- =============================================================================
-- Function: public.register_doctor_with_verification
-- =============================================================================

CREATE OR REPLACE FUNCTION public.register_doctor_with_verification(p_auth_id uuid, p_email text, p_first_name text, p_last_name text, p_syndicate_num text, p_hospital_id text, p_gender gender_type, p_birth_date date, p_phone text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    is_syndicate_valid  BOOLEAN;
    is_syndicate_used   BOOLEAN;
    is_hospital_exists  BOOLEAN;
    is_hospital_match   BOOLEAN;
BEGIN

    -- syndicate number (numbers only)
    IF p_syndicate_num !~ '^\d+$' THEN
        RETURN json_build_object('success', false,
            'message', 'Syndicate number must contain numbers only');
    END IF;

    -- The syndicate number is present and active
    SELECT EXISTS (
        SELECT 1 FROM public.syndicate_doctors_list
        WHERE syndicate_number = p_syndicate_num
          AND status = 'active'::public.doctor_status
    ) INTO is_syndicate_valid;

    IF NOT is_syndicate_valid THEN
        RETURN json_build_object('success', false,
            'message', 'The syndicate number is incorrect or inactive');
    END IF;

    --The syndicate number has not been used before
    SELECT EXISTS (
        SELECT 1 FROM public.doctors
        WHERE syndicate_number = p_syndicate_num
    ) INTO is_syndicate_used;

    IF is_syndicate_used THEN
        RETURN json_build_object('success', false,
            'message', 'The syndicate number is already registered to another doctor');
    END IF;

    --The hospital is located
    SELECT EXISTS (
        SELECT 1 FROM public.hospitals
        WHERE hospital_id = p_hospital_id
    ) INTO is_hospital_exists;

    IF NOT is_hospital_exists THEN
        RETURN json_build_object('success', false,
            'message', 'Hospital code not found');
    END IF;

    -- The doctor actually works at this hospital
    SELECT EXISTS (
        SELECT 1 FROM public.syndicate_doctor_hospitals
        WHERE syndicate_number = p_syndicate_num
          AND hospital_id = p_hospital_id
    ) INTO is_hospital_match;

    IF NOT is_hospital_match THEN
        RETURN json_build_object('success', false,
            'message', 'This syndicate number does not belong to the selected hospital');
    END IF;

    -- register doctor 
    INSERT INTO public.doctors (
        doctor_id, first_name, last_name, syndicate_number,
        hospital_id, gender, birth_date, phone_number
    )
    VALUES (
        p_auth_id, p_first_name, p_last_name, p_syndicate_num,
        p_hospital_id, p_gender, p_birth_date, p_phone
    )
    ON CONFLICT (doctor_id) DO NOTHING;

    RETURN json_build_object('success', true,
        'message', 'The doctor data has been successfully registered');

EXCEPTION WHEN OTHERS THEN
    RETURN json_build_object('success', false,
        'message', 'Error: ' || SQLERRM);
END;
$function$;