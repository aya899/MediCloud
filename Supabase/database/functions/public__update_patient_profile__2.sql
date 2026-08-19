-- =============================================================================
-- Function: public.update_patient_profile
-- =============================================================================

CREATE OR REPLACE FUNCTION public.update_patient_profile(p_first_name text DEFAULT NULL::text, p_last_name text DEFAULT NULL::text, p_phone_number text DEFAULT NULL::text, p_height integer DEFAULT NULL::integer, p_weight integer DEFAULT NULL::integer, p_blood_type text DEFAULT NULL::text, p_has_diabetes boolean DEFAULT NULL::boolean, p_has_hypertension boolean DEFAULT NULL::boolean, p_is_smoker boolean DEFAULT NULL::boolean, p_photo_url text DEFAULT NULL::text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_patient_id UUID;
BEGIN
    v_patient_id := auth.uid();

    UPDATE patients SET
        first_name = COALESCE(p_first_name, first_name),
        last_name = COALESCE(p_last_name, last_name),
        phone_number = COALESCE(p_phone_number, phone_number),
        height = COALESCE(p_height, height),
        weight = COALESCE(p_weight, weight),
        blood_type = COALESCE(p_blood_type::public.blood_group, blood_type),
        has_diabetes = COALESCE(p_has_diabetes, has_diabetes),
        has_hypertension = COALESCE(p_has_hypertension, has_hypertension),
        is_smoker = COALESCE(p_is_smoker, is_smoker),
        photo_url = COALESCE(p_photo_url, photo_url)
    WHERE id = v_patient_id;

    IF NOT FOUND THEN
        RETURN json_build_object('success', false, 'error', 'Patient not found');
    END IF;

    RETURN json_build_object('success', true, 'message', 'Profile updated successfully');
END;
$function$;