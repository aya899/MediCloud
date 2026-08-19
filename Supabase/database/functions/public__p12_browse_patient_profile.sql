-- =============================================================================
-- Function: public.p12_browse_patient_profile
-- =============================================================================

CREATE OR REPLACE FUNCTION public.p12_browse_patient_profile(p_id uuid)
 RETURNS TABLE(profile_json json)
 LANGUAGE plpgsql
AS $function$
BEGIN
    RETURN QUERY
    SELECT json_build_object(
        'personal_info', json_build_object(
            'full_name', (p.first_name || ' ' || p.last_name),
            'national_id', p.national_id,
            'phone', p.phone_number,
            'birth_date', p.birth_date,
            'gender', p.gender::TEXT
        ),
        'medical_info', json_build_object(
            'blood_type', p.blood_type::TEXT,
            'height', p.height,
            'weight', p.weight,
            'chronic_diseases', json_build_object(
                'diabetes', p.has_diabetes,
                'hypertension', p.has_hypertension,
                'smoker', p.is_smoker
            )
        ),
        'emergency_contacts', (
            SELECT json_agg(relative)
            FROM (
                SELECT relative_name, relationship_to_patient, relative_phone
                FROM public.patient_relatives
                WHERE patient_id = p_id
            ) relative
        ),
        'insurance_details', json_build_object(
            'is_verified', p.is_insurance_verified,
            'hospital', (SELECT name FROM public.hospitals WHERE hospital_id = p.assigned_hospital_id)
        )
    )
    FROM public.patients p
    WHERE p.id = p_id;
END;
$function$;