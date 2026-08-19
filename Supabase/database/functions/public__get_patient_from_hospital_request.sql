-- =============================================================================
-- Function: public.get_patient_from_hospital_request
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_patient_from_hospital_request(p_request_id uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_hospital_id TEXT;
    v_patient_id UUID;
    v_request_status TEXT;
    v_result JSON;
BEGIN
    SELECT hospital_id INTO v_hospital_id
    FROM hospitals WHERE auth_id = auth.uid();

    IF v_hospital_id IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Not authorized as hospital');
    END IF;

    SELECT patient_id, status
    INTO v_patient_id, v_request_status
    FROM hospital_join_requests
    WHERE request_id = p_request_id
      AND hospital_id = v_hospital_id;

    IF v_patient_id IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Request not found');
    END IF;

    SELECT json_build_object(
        'request_id', p_request_id,
        'request_status', v_request_status,
        'patient_id', p.id,
        'first_name', p.first_name,
        'last_name', p.last_name,
        'photo_url', p.photo_url,
        'email', pr.email,
        'phone_number', p.phone_number,
        'national_id', p.national_id,
        'gender', p.gender,
        'birth_date', p.birth_date,
        -- 'emergency_contact_info', p.emergency_contact_info,
        'height', p.height,
        'weight', p.weight,
        'blood_type', p.blood_type,
        'has_diabetes', p.has_diabetes,
        'has_hypertension', p.has_hypertension,
        'is_smoker', p.is_smoker,
        'resting_bp_systolic', p.resting_bp_systolic,
        'cholesterol_level', p.cholesterol_level,
        'is_insurance_verified', p.is_insurance_verified,
        'current_hospital', (
            SELECT json_build_object(
                'hospital_id', h.hospital_id,
                'name', h.name
            )
            FROM hospitals h
            WHERE h.hospital_id = p.assigned_hospital_id
        ),
        'current_doctor', (
            SELECT json_build_object(
                'doctor_id', d.doctor_id,
                'name', d.first_name || ' ' || d.last_name
            )
            FROM doctors d
            WHERE d.doctor_id = p.assigned_doctor_id
        )
    )
    INTO v_result
    FROM patients p
    LEFT JOIN profiles pr ON p.id = pr.id
    WHERE p.id = v_patient_id;

    IF v_result IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Patient not found');
    END IF;

    RETURN json_build_object('success', true, 'patient', v_result);
END;
$function$;