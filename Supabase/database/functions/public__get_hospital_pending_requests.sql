-- =============================================================================
-- Function: public.get_hospital_pending_requests
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_hospital_pending_requests()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE 
    v_hospital_id TEXT;
    v_result json;
BEGIN 
    SELECT hospital_id INTO v_hospital_id 
    FROM hospitals 
    WHERE auth_id = auth.uid();

    IF v_hospital_id IS NULL THEN 
        RETURN json_build_object('success', false, 'error', 'Hospital not found');
    END IF;

    SELECT json_build_object(
        'success', true,
        'hospital_id', v_hospital_id,
        'pending_requests', (
            SELECT COALESCE(json_agg(json_build_object(
                'request_id', hjr.request_id,
                'patient_id', hjr.patient_id,
                'patient_name', p.first_name || ' ' || p.last_name,
                'patient_photo', p.photo_url,
                'patient_email', pr.email,
                'patient_gender', p.gender,
                'patient_phone', p.phone_number,
                'patient_blood_type', p.blood_type,
                'has_diabetes', p.has_diabetes,
                'has_hypertension', p.has_hypertension,
                'is_smoker', p.is_smoker,
                'requested_at', hjr.created_at
            ) ORDER BY hjr.created_at ASC), '[]'::json)
            FROM hospital_join_requests hjr
            JOIN patients p ON hjr.patient_id = p.id
            LEFT JOIN profiles pr ON p.id = pr.id
            WHERE hjr.hospital_id = v_hospital_id
              AND hjr.status = 'pending'
        ),
        'all_requests', (
            SELECT COALESCE(json_agg(json_build_object(
                'request_id', hjr.request_id,
                'patient_name', p.first_name || ' ' || p.last_name,
                'patient_photo', p.photo_url,
                'patient_email', pr.email,
                'status', hjr.status,
                'requested_at', hjr.created_at,
                'reviewed_at', hjr.reviewed_at
            ) ORDER BY hjr.created_at DESC), '[]'::json)
            FROM hospital_join_requests hjr
            JOIN patients p ON hjr.patient_id = p.id
            LEFT JOIN profiles pr ON p.id = pr.id
            WHERE hjr.hospital_id = v_hospital_id
        )
    ) INTO v_result;

    RETURN v_result;
END;
$function$;