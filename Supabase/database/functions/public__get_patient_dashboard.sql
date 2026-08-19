-- =============================================================================
-- Function: public.get_patient_dashboard
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_patient_dashboard(p_patient_id text)
 RETURNS TABLE(avg_heart_rate numeric, max_heart_rate integer, min_heart_rate integer, avg_oxygen double precision, total_alerts_this_month bigint, last_reading_time timestamp with time zone)
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    v_patient_uuid UUID;
BEGIN
    v_patient_uuid := p_patient_id::UUID;

    RETURN QUERY
    SELECT 
        ROUND(AVG(heart_rate), 1) as avg_heart_rate,
        MAX(heart_rate) as max_heart_rate,
        MIN(heart_rate) as min_heart_rate,
        ROUND(AVG(blood_oxygen)::numeric, 1)::double precision as avg_oxygen,
        (SELECT COUNT(*) FROM public.emergency_alerts 
         WHERE patient_id = v_patient_uuid 
         AND created_at > (NOW() - INTERVAL '30 days')) as total_alerts_this_month,
        (SELECT MAX(created_at) FROM public.heart_health_readings 
         WHERE patient_id = v_patient_uuid) as last_reading_time
    FROM 
        public.heart_health_readings
    WHERE 
        patient_id = v_patient_uuid;
END;
$function$;