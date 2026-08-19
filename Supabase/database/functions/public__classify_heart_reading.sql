-- =============================================================================
-- Function: public.classify_heart_reading
-- =============================================================================

CREATE OR REPLACE FUNCTION public.classify_heart_reading(p_patient_id uuid, p_heart_rate integer, p_blood_oxygen double precision DEFAULT NULL::double precision)
 RETURNS health_status
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_age INT;
    v_patient_exists BOOLEAN;
BEGIN
    SELECT 
        EXISTS(SELECT 1 FROM patients WHERE id = p_patient_id),
        COALESCE(EXTRACT(YEAR FROM age(NOW(), p.birth_date))::INT, 30)
    INTO v_patient_exists, v_age
    FROM patients p
    WHERE p.id = p_patient_id;

    -- Default to adult if patient unknown or age missing
    IF NOT COALESCE(v_patient_exists, false) OR v_age IS NULL THEN
        v_age := 30;
    END IF;

    IF v_age <= 17 THEN
        -- CHILD thresholds
        IF p_heart_rate < 40 OR p_heart_rate > 180 THEN RETURN 'critical'::public.health_status; END IF;
        IF p_blood_oxygen IS NOT NULL AND p_blood_oxygen < 85 THEN RETURN 'critical'::public.health_status; END IF;
        IF p_heart_rate < 60 OR p_heart_rate > 140 THEN RETURN 'warning'::public.health_status; END IF;
        IF p_blood_oxygen IS NOT NULL AND p_blood_oxygen < 92 THEN RETURN 'warning'::public.health_status; END IF;
        RETURN 'normal'::public.health_status;
    ELSIF v_age <= 64 THEN
        -- ADULT thresholds
        IF p_heart_rate < 30 OR p_heart_rate > 200 THEN RETURN 'critical'::public.health_status; END IF;
        IF p_blood_oxygen IS NOT NULL AND p_blood_oxygen < 85 THEN RETURN 'critical'::public.health_status; END IF;
        IF p_heart_rate < 50 OR p_heart_rate > 150 THEN RETURN 'warning'::public.health_status; END IF;
        IF p_blood_oxygen IS NOT NULL AND p_blood_oxygen < 92 THEN RETURN 'warning'::public.health_status; END IF;
        RETURN 'normal'::public.health_status;
    ELSE
        -- ELDERLY thresholds
        IF p_heart_rate < 35 OR p_heart_rate > 180 THEN RETURN 'critical'::public.health_status; END IF;
        IF p_blood_oxygen IS NOT NULL AND p_blood_oxygen < 85 THEN RETURN 'critical'::public.health_status; END IF;
        IF p_heart_rate < 45 OR p_heart_rate > 130 THEN RETURN 'warning'::public.health_status; END IF;
        IF p_blood_oxygen IS NOT NULL AND p_blood_oxygen < 92 THEN RETURN 'warning'::public.health_status; END IF;
        RETURN 'normal'::public.health_status;
    END IF;
END;
$function$;