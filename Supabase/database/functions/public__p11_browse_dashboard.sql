-- =============================================================================
-- Function: public.p11_browse_dashboard
-- =============================================================================

CREATE OR REPLACE FUNCTION public.p11_browse_dashboard(p_id uuid)
 RETURNS TABLE(dashboard_json json)
 LANGUAGE plpgsql
AS $function$
BEGIN
    RETURN QUERY
    SELECT json_build_object(
        'patient_profile', json_build_object(
            'full_name', (p.first_name || ' ' || p.last_name),
            'secure_pin', p.secure_pin,
            'insurance_status', p.is_insurance_verified
        ),
        'latest_vitals', (
            SELECT json_build_object(
                'heart_rate', hhr.heart_rate,
                'blood_oxygen', hhr.blood_oxygen,
                'status', hhr.reading_status,
                'last_update', hhr.created_at
            )
            FROM public.heart_health_readings hhr
            WHERE hhr.patient_id = p_id
            ORDER BY hhr.created_at DESC
            LIMIT 1
        ),
        'active_alerts', (
            SELECT json_agg(alert)
            FROM (
                SELECT alert_type, severity, message, created_at
                FROM public.emergency_alerts
                WHERE patient_id = p_id AND is_acknowledged = false
            ) alert
        ),
        'assigned_medical_team', json_build_object(
            'doctor', (d.first_name || ' ' || d.last_name),
            'hospital', h.name
        )
    )
    FROM public.patients p
    LEFT JOIN public.doctors d ON p.assigned_doctor_id = d.doctor_id
    LEFT JOIN public.hospitals h ON p.assigned_hospital_id = h.hospital_id
    WHERE p.id = p_id;
END;
$function$;