-- =============================================================================
-- Function: public.get_doctor_pending_requests
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_doctor_pending_requests()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_doctor_id UUID;
    v_result JSON;
BEGIN
    SELECT doctor_id INTO v_doctor_id
    FROM doctors
    WHERE doctor_id = auth.uid();

    IF v_doctor_id IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Doctor not found');
    END IF;

    SELECT json_build_object(
        'success', true,
        'doctor_id', v_doctor_id,
        'pending_requests', (
            SELECT COALESCE(json_agg(json_build_object(
                'request_id', dfr.request_id,
                'patient_id', dfr.patient_id,
                'patient_name', p.first_name || ' ' || p.last_name,
                'patient_gender', p.gender,
                'patient_age', EXTRACT(YEAR FROM AGE(NOW(), p.birth_date)),
                'patient_phone', p.phone_number,
                'patient_blood_type', p.blood_type,
                'has_diabetes', p.has_diabetes,
                'has_hypertension', p.has_hypertension,
                'is_smoker', p.is_smoker,
                'requested_at', dfr.created_at
            ) ORDER BY dfr.created_at ASC), '[]'::json)
            FROM doctor_followup_requests dfr
            JOIN patients p ON dfr.patient_id = p.id
            WHERE dfr.doctor_id = v_doctor_id
              AND dfr.status = 'pending'
        ),
        'total_patients', (
            SELECT COUNT(*)
            FROM doctor_followup_requests
            WHERE doctor_id = v_doctor_id
              AND status = 'approved'
        ),
        'all_requests', (
            SELECT COALESCE(json_agg(json_build_object(
                'request_id', dfr.request_id,
                'patient_name', p.first_name || ' ' || p.last_name,
                'status', dfr.status,
                'requested_at', dfr.created_at,
                'reviewed_at', dfr.reviewed_at
            ) ORDER BY dfr.created_at DESC), '[]'::json)
            FROM doctor_followup_requests dfr
            JOIN patients p ON dfr.patient_id = p.id
            WHERE dfr.doctor_id = v_doctor_id
        )
    ) INTO v_result;

    RETURN v_result;
END;
$function$;