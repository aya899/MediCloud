-- =============================================================================
-- Function: public.p20_browse_doctor_home
-- =============================================================================

CREATE OR REPLACE FUNCTION public.p20_browse_doctor_home(d_id uuid)
 RETURNS TABLE(doctor_home_json json)
 LANGUAGE plpgsql
AS $function$
BEGIN
    RETURN QUERY
    SELECT json_build_object(
        'doctor_info', json_build_object(
            'full_name', (d.first_name || ' ' || d.last_name),
            'syndicate_number', d.syndicate_number,
            'hospital_name', h.name,
            'status', d.status
        ),
        'assigned_patients_summary', (
            SELECT json_agg(patient_item)
            FROM (
                SELECT 
                    p.id AS patient_id,
                    (p.first_name || ' ' || p.last_name) AS patient_name,
                    p.blood_type::TEXT,
                    (SELECT reading_status FROM public.heart_health_readings WHERE patient_id = p.id ORDER BY created_at DESC LIMIT 1) AS last_health_status
                FROM public.patients p
                WHERE p.assigned_doctor_id = d_id
            ) patient_item
        ),
        'recent_notifications', (
            SELECT json_agg(notification)
            FROM (
                SELECT title, message, created_at
                FROM public.doctor_notifications
                WHERE doctor_id = d_id AND is_read = false
                ORDER BY created_at DESC
                LIMIT 5
            ) notification
        )
    )
    FROM public.doctors d
    LEFT JOIN public.hospitals h ON d.hospital_id = h.hospital_id
    WHERE d.doctor_id = d_id;
END;
$function$;