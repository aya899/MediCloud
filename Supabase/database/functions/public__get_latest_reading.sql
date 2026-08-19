-- =============================================================================
-- Function: public.get_latest_reading
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_latest_reading()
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
        'heart_rate', r.heart_rate,
        'blood_oxygen', r.blood_oxygen,
        'reading_status', r.reading_status,
        'created_at', r.created_at,
        'device', json_build_object(
            'device_id', wd.device_id,
            'device_name', wd.device_name,
            'status', wd.status,
            'last_sync_at', wd.last_sync_at
        )
    )
    INTO v_result
    FROM heart_health_readings r
    LEFT JOIN wearable_devices wd ON r.device_id = wd.device_id
    WHERE r.patient_id = v_patient_id
    ORDER BY r.created_at DESC
    LIMIT 1;

    IF v_result IS NULL THEN
        RETURN json_build_object(
            'success', true,
            'has_reading', false,
            'message', 'No readings found'
        );
    END IF;

    RETURN json_build_object(
        'success', true,
        'has_reading', true,
        'reading', v_result
    );
END;
$function$;