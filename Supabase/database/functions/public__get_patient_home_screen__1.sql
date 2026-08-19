-- =============================================================================
-- Function: public.get_patient_home_screen
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_patient_home_screen(p_patient_id text)
 RETURNS TABLE(patient_full_name text, latest_heart_rate integer, latest_blood_oxygen double precision, health_status health_status, active_alerts_count bigint, assigned_doctor_name text, assigned_hospital_name text)
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    v_patient_uuid UUID;
BEGIN
    v_patient_uuid := p_patient_id::UUID;

    RETURN QUERY
    SELECT 
        (p.first_name || ' ' || p.last_name)::TEXT,
        hhr.heart_rate,
        hhr.blood_oxygen,
        hhr.reading_status,
        (SELECT COUNT(*) FROM public.emergency_alerts ea 
         WHERE ea.patient_id = v_patient_uuid AND ea.is_acknowledged = false),
        (d.first_name || ' ' || d.last_name)::TEXT,
        h.name
    FROM 
        public.patients p
    LEFT JOIN LATERAL (
        SELECT heart_rate, blood_oxygen, reading_status 
        FROM public.heart_health_readings 
        WHERE patient_id = v_patient_uuid 
        ORDER BY created_at DESC 
        LIMIT 1
    ) hhr ON true
    LEFT JOIN public.doctors d ON p.assigned_doctor_id = d.doctor_id
    LEFT JOIN public.hospitals h ON p.assigned_hospital_id = h.hospital_id
    WHERE 
        p.id = v_patient_uuid;
END;
$function$;