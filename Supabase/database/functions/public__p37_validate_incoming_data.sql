-- =============================================================================
-- Function: public.p37_validate_incoming_data
-- =============================================================================

CREATE OR REPLACE FUNCTION public.p37_validate_incoming_data(p_heart_rate integer, p_blood_oxygen double precision, p_systolic_bp integer, p_diastolic_bp integer)
 RETURNS boolean
 LANGUAGE plpgsql
AS $function$
BEGIN
    -- 1. Physiological Feasibility Check
    -- If any value is physically impossible for a human, it's invalid.
    
    IF p_heart_rate < 0 OR p_heart_rate > 300 THEN
        RETURN false; -- Heart rate impossible
    END IF;

    IF p_blood_oxygen < 0 OR p_blood_oxygen > 100 THEN
        RETURN false; -- Oxygen percentage impossible
    END IF;

    IF p_systolic_bp < 0 OR p_systolic_bp > 300 THEN
        RETURN false; -- BP impossible
    END IF;
    
    -- 2. Logical Consistency Check (Systolic must be > Diastolic)
    IF p_systolic_bp <= p_diastolic_bp THEN
        RETURN false; -- Improper BP reading
    END IF;

    -- If all checks pass
    RETURN true;
END;
$function$;