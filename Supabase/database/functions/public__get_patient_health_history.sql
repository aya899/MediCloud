-- =============================================================================
-- Function: public.get_patient_health_history
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_patient_health_history(p_patient_id uuid, p_entered_pin text)
 RETURNS TABLE(reading_date timestamp with time zone, heart_rate integer, blood_oxygen double precision, status_text text)
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
BEGIN
    IF EXISTS (SELECT 1 FROM public.patients WHERE id = p_patient_id AND pin_code = p_entered_pin) THEN
        RETURN QUERY
        SELECT 
            created_at,
            heart_rate,
            blood_oxygen,
            reading_status::TEXT 
        FROM 
            public.heart_health_readings
        WHERE 
            patient_id = p_patient_id
        ORDER BY 
            created_at DESC;
    ELSE
        RAISE EXCEPTION 'Invalid PIN Code. Access Denied.';
    END IF;
END;
$function$;