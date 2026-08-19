-- =============================================================================
-- Function: public.get_patient_home_screen_json
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_patient_home_screen_json(p_patient_id text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    v_result JSONB;
BEGIN
    SELECT jsonb_build_object(
        'status', 'success',
        'timestamp', NOW(),
        'patient_info', jsonb_build_object(
            'full_name', p.first_name || ' ' || p.last_name,
            'assigned_doctor', COALESCE(d.first_name || ' ' || d.last_name, 'No Doctor Assigned')
        ),
        'latest_vitals', (
            SELECT jsonb_build_object(
                'heart_rate', hr.heart_rate,
                'blood_oxygen', hr.blood_oxygen,
                'reading_time', hr.created_at,
                'status', hr.reading_status
            )
            FROM public.heart_health_readings hr
            WHERE hr.patient_id = p_patient_id::UUID
            ORDER BY hr.created_at DESC
            LIMIT 1
        ),
        'emergency_alerts_count', (
            SELECT COUNT(*) 
            FROM public.emergency_alerts 
            WHERE patient_id = p_patient_id::UUID AND is_acknowledged = false
        )
    ) INTO v_result
    FROM public.patients p
    LEFT JOIN public.doctors d ON p.assigned_doctor_id = d.doctor_id
    WHERE p.id = p_patient_id::UUID;

    RETURN v_result;
END;
$function$;