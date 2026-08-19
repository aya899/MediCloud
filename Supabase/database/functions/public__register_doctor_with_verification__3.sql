-- =============================================================================
-- Function: public.register_doctor_with_verification
-- =============================================================================

CREATE OR REPLACE FUNCTION public.register_doctor_with_verification(p_email text, p_password text, p_first_name text, p_last_name text, p_syndicate_num text, p_hospital_id text, p_gender gender_type, p_birth_date date, p_phone text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    is_syndicate_valid  BOOLEAN;
    is_syndicate_used   BOOLEAN;
    is_hospital_exists  BOOLEAN;
    is_hospital_match   BOOLEAN;
    v_auth_id           UUID;
BEGIN

    -- 0. أرقام بس في رقم النقابة
    IF p_syndicate_num !~ '^\d+$' THEN
        RETURN json_build_object('success', false,
            'message', 'Syndicate number must contain numbers only');
    END IF;

    -- 1. رقم النقابة موجود وـ active
    SELECT EXISTS (
        SELECT 1 FROM public.syndicate_doctors_list
        WHERE syndicate_number = p_syndicate_num
          AND status = 'active'::public.doctor_status
    ) INTO is_syndicate_valid;

    IF NOT is_syndicate_valid THEN
        RETURN json_build_object('success', false,
            'message', 'The syndicate number is incorrect or inactive');
    END IF;

    -- 2. رقم النقابة مش مستخدم قبل كده
    SELECT EXISTS (
        SELECT 1 FROM public.doctors
        WHERE syndicate_number = p_syndicate_num
    ) INTO is_syndicate_used;

    IF is_syndicate_used THEN
        RETURN json_build_object('success', false,
            'message', 'The syndicate number is already registered to another doctor');
    END IF;

    -- 3. المستشفى موجودة
    SELECT EXISTS (
        SELECT 1 FROM public.hospitals
        WHERE hospital_id = p_hospital_id
    ) INTO is_hospital_exists;

    IF NOT is_hospital_exists THEN
        RETURN json_build_object('success', false,
            'message', 'Hospital code not found');
    END IF;

    -- 4. الدكتور فعلاً بيشتغل في المستشفى دي
    SELECT EXISTS (
        SELECT 1 FROM public.syndicate_doctor_hospitals
        WHERE syndicate_number = p_syndicate_num
          AND hospital_id = p_hospital_id
    ) INTO is_hospital_match;

    IF NOT is_hospital_match THEN
        RETURN json_build_object('success', false,
            'message', 'This syndicate number does not belong to the selected hospital');
    END IF;

    -- ✅ كل الـ checks اتعدت

    -- 5. insert في auth.users
    v_auth_id := gen_random_uuid();

    INSERT INTO auth.users (
        id,
        instance_id,
        email,
        encrypted_password,
        email_confirmed_at,
        raw_user_meta_data,
        raw_app_meta_data,
        aud,
        role,
        created_at,
        updated_at,
        confirmation_token,
        recovery_token
    ) VALUES (
        v_auth_id,
        '00000000-0000-0000-0000-000000000000',
        p_email,
        crypt(p_password, gen_salt('bf')),
        NOW(),
        jsonb_build_object('role', 'doctor'),
        jsonb_build_object('provider', 'email', 'providers', ARRAY['email']),
        'authenticated',
        'authenticated',
        NOW(),
        NOW(),
        '',
        ''
    );

    -- 6. insert في profiles (الـ trigger هيعمله بس ON CONFLICT للأمان)
    INSERT INTO public.profiles (id, email, role)
    VALUES (v_auth_id, p_email, 'doctor'::public.user_role)
    ON CONFLICT (id) DO NOTHING;

    -- 7. insert في doctors
    INSERT INTO public.doctors (
        doctor_id, first_name, last_name, syndicate_number,
        hospital_id, gender, birth_date, phone_number
    ) VALUES (
        v_auth_id, p_first_name, p_last_name, p_syndicate_num,
        p_hospital_id, p_gender, p_birth_date, p_phone
    );

    RETURN json_build_object(
        'success', true,
        'message', 'Doctor registered successfully',
        'doctor_id', v_auth_id
    );

EXCEPTION WHEN OTHERS THEN
    RETURN json_build_object('success', false,
        'message', 'Error: ' || SQLERRM);
END;
$function$;