-- =============================================================================
-- Function: public.register_patient
-- =============================================================================

CREATE OR REPLACE FUNCTION public.register_patient(p_first_name text, p_last_name text, p_national_id text, p_mother_name text DEFAULT NULL::text, p_gender gender_type DEFAULT NULL::gender_type, p_phone_number text DEFAULT NULL::text, p_birth_date date DEFAULT NULL::date, p_blood_type blood_group DEFAULT NULL::blood_group, p_height double precision DEFAULT NULL::double precision, p_weight double precision DEFAULT NULL::double precision, p_has_diabetes boolean DEFAULT false, p_has_hypertension boolean DEFAULT false, p_is_smoker boolean DEFAULT false, p_relative_name text DEFAULT NULL::text, p_relative_relation text DEFAULT NULL::text, p_relative_phone text DEFAULT NULL::text, p_relative_email text DEFAULT NULL::text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    v_user_id UUID := auth.uid();
    v_email   TEXT;
    v_service_key TEXT;
BEGIN

    v_service_key := public.get_service_role_key();

    -- Get patient's email from profiles
    SELECT email INTO v_email
    FROM public.profiles
    WHERE id = v_user_id;

    -- Update the patient row
    UPDATE public.patients SET
        first_name      = p_first_name,
        last_name       = p_last_name,
        national_id     = p_national_id,
        mother_name     = p_mother_name,
        gender          = p_gender,
        phone_number    = p_phone_number,
        birth_date      = p_birth_date,
        blood_type      = p_blood_type,
        height          = p_height,
        weight          = p_weight,
        has_diabetes    = p_has_diabetes,
        has_hypertension = p_has_hypertension,
        is_smoker       = p_is_smoker
    WHERE id = v_user_id;

    IF NOT FOUND THEN
        RETURN json_build_object(
            'success', false,
            'error', 'Patient record not found. Are you logged in?'
        );
    END IF;

    -- Add relative if provided
    IF p_relative_name IS NOT NULL AND p_relative_phone IS NOT NULL THEN
        INSERT INTO public.patient_relatives (
            patient_id, relative_name, relationship_to_patient,
            relative_phone, relative_email
        ) VALUES (
            v_user_id, p_relative_name, p_relative_relation,
            p_relative_phone, p_relative_email
        );
    END IF;

    -- Only fires if we have an email address
    IF v_email IS NOT NULL THEN
        PERFORM net.http_post(
            url     := 'https://bbqgvoxvrojhcykbrvcn.supabase.co/functions/v1/send-welcome-email',
            headers := jsonb_build_object(
                'Content-Type',  'application/json',
                'Authorization', 'Bearer ' || v_service_key
            ),
            body    := jsonb_build_object(
                  'id',               v_user_id,
                  'email',            v_email,
                  'first_name',       p_first_name,
                  'last_name',        p_last_name,
                  'national_id',      p_national_id,
                   'mother_name',      p_mother_name,
                  'gender',           p_gender::TEXT,
                  'phone_number',     p_phone_number,
                  'birth_date',       p_birth_date::TEXT,
                  'blood_type',       p_blood_type::TEXT,
                  'height',           p_height,
                   'weight',           p_weight,
                   'has_diabetes',     p_has_diabetes,
                    'has_hypertension', p_has_hypertension,
                    'is_smoker',        p_is_smoker,
                    'relative_name',    p_relative_name,
                    'relative_phone',   p_relative_phone,
                    'relative_email',   p_relative_email
            )
        );
    END IF;

    -- Return ALL data
    RETURN json_build_object(
        'success',          true,
        'id',               v_user_id,           
        'email',            v_email,
        'first_name',       p_first_name,
        'last_name',        p_last_name,
        'national_id',      p_national_id,
        'mother_name',      p_mother_name,
        'gender',           p_gender,
        'phone_number',     p_phone_number,
        'birth_date',       p_birth_date,
        'blood_type',       p_blood_type,
        'height',           p_height,
        'weight',           p_weight,
        'has_diabetes',     p_has_diabetes,
        'has_hypertension', p_has_hypertension,
        'is_smoker',        p_is_smoker,
        'relative_name',    p_relative_name,
        'relative_phone',   p_relative_phone,
        'relative_email',   p_relative_email
    );
END;
$function$;