-- =============================================================================
-- Function: public.get_patient_home_screen
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_patient_home_screen(p_patient_id uuid)
 RETURNS TABLE(patient_full_name text, latest_heart_rate integer, latest_blood_oxygen double precision, health_status health_status, active_alerts_count bigint, assigned_doctor_name text, assigned_hospital_name text)
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
BEGIN
    RETURN QUERY
    SELECT 
        (p.first_name || ' ' || p.last_name)::TEXT as patient_full_name,
        hhr.heart_rate,
        hhr.blood_oxygen,
        hhr.reading_status,
        (SELECT COUNT(*) FROM public.emergency_alerts ea 
         WHERE ea.patient_id = p_patient_id AND ea.is_acknowledged = false) as active_alerts_count,
        (d.first_name || ' ' || d.last_name)::TEXT as assigned_doctor_name,
        h.name as assigned_hospital_name
    FROM 
        public.patients p
    LEFT JOIN LATERAL (
        -- بنجيب آخر قراءة صحية للمريض ده فقط
        SELECT heart_rate, blood_oxygen, reading_status 
        FROM public.heart_health_readings 
        WHERE patient_id = p_patient_id 
        ORDER BY created_at DESC 
        LIMIT 1
    ) hhr ON true
    LEFT JOIN public.doctors d ON p.assigned_doctor_id = d.doctor_id
    LEFT JOIN public.hospitals h ON p.assigned_hospital_id = h.hospital_id
    WHERE 
        p.id = p_patient_id;
END;
$function$;