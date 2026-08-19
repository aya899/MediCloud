-- =============================================================================
-- Function: public.get_care_plan_detail
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_care_plan_detail(p_plan_id uuid)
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
        'plan_id', cp.id,
        'pdf_url', cp.pdf_url,
        -- 'status', cp.status,

        -- Doctor details
        'doctor', json_build_object(
            'doctor_id', d.doctor_id,
            'name', COALESCE(d.first_name || ' ' || d.last_name, 'Unknown'),
            'photo_url', d.photo_url,
            'specialization', sd.specialization,
            'phone_number', d.phone_number,
            'bio', d.bio
        ),

        -- Hospital that the doctor belongs to
        'hospital', (
            SELECT json_build_object(
                'hospital_id', h.hospital_id,
                'name', h.name
            )
            FROM hospitals h
            WHERE h.hospital_id = d.hospital_id
        ),

        -- Most recent diagnosis session (context for why this plan was created)
        'latest_diagnosis', (
            SELECT json_build_object(
                'session_id', ds.session_id,
                'diagnosis_name', md.diagnosis_name,
                'severity', md.severity,
                'risk_score', ds.probability_score,
                'completed_at', ds.completed_at
            )
            FROM diagnostic_sessions ds
            LEFT JOIN medical_diagnoses md ON ds.final_diagnosis_id = md.diagnosis_id
            WHERE ds.patient_id = v_patient_id
              AND ds.status IN ('completed', 'emergency_stop')
            ORDER BY ds.completed_at DESC
            LIMIT 1
        ),

        'created_at', cp.created_at
        -- 'updated_at', cp.updated_at
    )
    INTO v_result
    FROM care_plans cp
    LEFT JOIN doctors d ON cp.doctor_id = d.doctor_id
    LEFT JOIN syndicate_doctors_list sd ON d.syndicate_number = sd.syndicate_number
    WHERE cp.id = p_plan_id
      AND cp.patient_id = v_patient_id;

    IF v_result IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Care plan not found');
    END IF;

    RETURN json_build_object(
        'success', true,
        'care_plan', v_result
    );
END;
$function$;