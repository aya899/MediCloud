-- =============================================================================
-- Function: public.get_doctor_patients_for_hospital
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_doctor_patients_for_hospital(p_doctor_id uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_hospital_id TEXT;
    v_patients JSON;
BEGIN
    SELECT hospital_id INTO v_hospital_id
    FROM hospitals WHERE auth_id = auth.uid();

    IF v_hospital_id IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Hospital not found');
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM doctors
        WHERE doctor_id = p_doctor_id AND hospital_id = v_hospital_id
    ) THEN
        RETURN json_build_object('success', false, 'error', 'Doctor not found in your hospital');
    END IF;

    SELECT COALESCE(json_agg(json_build_object(
        'patient_id', pt.id,
        'first_name', pt.first_name,
        'last_name', pt.last_name,
        'full_name', pt.first_name || ' ' || pt.last_name,
        'email', p.email,
        'phone_number', pt.phone_number,
        'photo_url', pt.photo_url,
        'gender', pt.gender,
        'birth_date', pt.birth_date,
        'blood_type', pt.blood_type,
        'has_diabetes', pt.has_diabetes,
        'has_hypertension', pt.has_hypertension,
        'is_smoker', pt.is_smoker,
        'is_insurance_verified', pt.is_insurance_verified
    ) ORDER BY pt.first_name, pt.last_name), '[]'::json)
    INTO v_patients
    FROM patients pt
    LEFT JOIN profiles p ON pt.id = p.id
    WHERE pt.assigned_doctor_id = p_doctor_id
      AND pt.assigned_hospital_id = v_hospital_id;

    RETURN json_build_object(
        'success', true,
        'doctor_id', p_doctor_id,
        'patients', v_patients,
        'total', (
            SELECT count(*)::int FROM patients
            WHERE assigned_doctor_id = p_doctor_id
              AND assigned_hospital_id = v_hospital_id
        )
    );
END;
$function$;