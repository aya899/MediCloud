-- =============================================================================
-- Function: public.register_doctor_with_verification
-- =============================================================================

CREATE OR REPLACE FUNCTION public.register_doctor_with_verification(p_email text, p_first_name text, p_last_name text, p_syndicate_num text, p_hospital_id uuid, p_gender gender_type, p_birth_date date, p_phone text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    p_auth_id UUID;
    is_syndicate_valid BOOLEAN;
    is_hospital_exists BOOLEAN;
    is_syndicate_used BOOLEAN;
BEGIN
    --Automatically retrieve the current user's ID from the session
    p_auth_id := auth.uid();

    --Make sure the person is actually logining
    IF p_auth_id IS NULL THEN
        RETURN json_build_object('success', false, 'message', 'Unauthorized: Please sign up first');
    END IF;

    -- Ensure the syndicate number is present and valid
    SELECT EXISTS (
        SELECT 1 FROM public.syndicate_doctors_list 
        WHERE syndicate_number = p_syndicate_num AND status = 'active'
    ) INTO is_syndicate_valid;

    IF NOT is_syndicate_valid THEN
        RETURN json_build_object('success', false, 'message', 'The syndicate number is incorrect or inactive');
    END IF;

    -- Make sure the syndicate number is not already in use (Prevent Duplicates)
    SELECT EXISTS (
        SELECT 1 FROM public.doctors WHERE syndicate_number = p_syndicate_num
    ) INTO is_syndicate_used;

    IF is_syndicate_used THEN
        RETURN json_build_object('success', false, 'message', 'The syndicate number is already registered to another doctor');
    END IF;

    --Confirm the presence of the hospital
    SELECT EXISTS (
        SELECT 1 FROM public.hospitals WHERE hospital_id = p_hospital_id
    ) INTO is_hospital_exists;

    IF NOT is_hospital_exists THEN
        RETURN json_build_object('success', false, 'message', 'Hospital code not found');
    END IF;

    -- If all the conditions are met, we will begin registration
    --Add the profile
    INSERT INTO public.profiles (id, email, role)
    VALUES (p_auth_id, p_email, 'Doctor')
    ON CONFLICT (id) DO UPDATE SET role = 'Doctor', email = EXCLUDED.email;

    -- add doctor data
    INSERT INTO public.doctors (
        doctor_id, first_name, last_name, syndicate_number, 
        hospital_id, gender, birth_date, phone_number
    )
    VALUES (
        p_auth_id, p_first_name, p_last_name, p_syndicate_num, 
        p_hospital_id, p_gender, p_birth_date, p_phone
    )
    ON CONFLICT (doctor_id) DO NOTHING;

    RETURN json_build_object('success', true, 'message', 'The doctor data has been successfully registered');

EXCEPTION WHEN OTHERS THEN
    RETURN json_build_object('success', false, 'message', 'Error: ' || SQLERRM);
END;
$function$;