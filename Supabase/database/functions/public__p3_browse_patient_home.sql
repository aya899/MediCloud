-- =============================================================================
-- Function: public.p3_browse_patient_home
-- =============================================================================

CREATE OR REPLACE FUNCTION public.p3_browse_patient_home(p_id uuid)
 RETURNS TABLE(full_name text, blood_type_text text, insurance_status boolean, last_heart_rate integer, last_oxygen double precision, reading_time timestamp with time zone, active_alerts_count bigint, assigned_doctor_name text)
 LANGUAGE plpgsql
AS $function$
BEGIN
    RETURN QUERY
    SELECT 
        (p.first_name || ' ' || p.last_name) AS full_name,
        p.blood_type::TEXT, -- تحويل الـ Enum لنص لتجنب أخطاء الأنواع
        p.is_insurance_verified,
        hhr.heart_rate,
        hhr.blood_oxygen,
        hhr.created_at,
        (SELECT COUNT(*) FROM public.emergency_alerts WHERE patient_id = p_id AND is_acknowledged = false),
        (d.first_name || ' ' || d.last_name) AS assigned_doctor_name
    FROM public.patients p
    LEFT JOIN public.heart_health_readings hhr ON p.id = hhr.patient_id
    LEFT JOIN public.doctors d ON p.assigned_doctor_id = d.doctor_id
    WHERE p.id = p_id
    ORDER BY hhr.created_at DESC
    LIMIT 1;
END;
$function$;