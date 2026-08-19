-- =============================================================================
-- Function: public.get_patient_profile
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_patient_profile()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_patient_id UUID;
    v_result JSON;
BEGIN
    v_patient_id := auth.uid();

    SELECT json_build_object(
        'success', true,
        'patient', json_build_object(
            'photo_url', p.photo_url,
            'first_name', p.first_name,
            'last_name', p.last_name,
            'email', pr.email,
            'national_id', p.national_id,
            'mother_name', p.mother_name,
            'phone_number', p.phone_number,
            'gender', p.gender,
            'birth_date', p.birth_date,
            'blood_type', p.blood_type,
            'height', p.height,
            'weight', p.weight,
            'has_diabetes', p.has_diabetes,
            'has_hypertension', p.has_hypertension,
            'is_smoker', p.is_smoker,
            'is_insurance_verified', p.is_insurance_verified,
            'assigned_hospital', (
                SELECT json_build_object(
                    'hospital_id', h.hospital_id,
                    'name', h.name
                )
                FROM hospitals h
                WHERE h.hospital_id = p.assigned_hospital_id
            ),
            'assigned_doctor', (
                SELECT json_build_object(
                    'doctor_id', d.doctor_id,
                    'name', d.first_name || ' ' || d.last_name
                )
                FROM doctors d
                WHERE d.doctor_id = p.assigned_doctor_id
            ),
            'created_at', p.created_at
        )
    )
    INTO v_result
    FROM patients p
    JOIN profiles pr ON p.id = pr.id
    WHERE p.id = v_patient_id;

    IF v_result IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Patient not found');
    END IF;

    RETURN v_result;
END;
$function$;