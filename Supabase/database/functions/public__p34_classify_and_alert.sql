-- =============================================================================
-- Function: public.p34_classify_and_alert
-- =============================================================================

CREATE OR REPLACE FUNCTION public.p34_classify_and_alert()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_status TEXT;
BEGIN
    -- 1. Check for NULL or INSUFFICIENT DATA
    IF NEW.heart_rate IS NULL OR NEW.blood_oxygen IS NULL THEN
        v_status := 'null';
    ELSIF NEW.heart_rate = 0 OR NEW.blood_oxygen = 0 THEN
        v_status := 'insufficient_data';
        
    -- 2. Check for CALIBRATING 
    -- (Logic: If the device started less than 30 seconds ago)
    ELSIF NEW.created_at < (SELECT MIN(created_at) + interval '30 seconds' 
                             FROM public.heart_health_readings 
                             WHERE device_id = NEW.device_id) THEN
        v_status := 'calibrating';

    -- 3. Check for CRITICAL (Using your 5% space/buffer)
    ELSIF NEW.heart_rate < 47 OR NEW.heart_rate > 136 OR 
          NEW.blood_oxygen < 88 OR 
          NEW.systolic_bp > 168 THEN
        v_status := 'critical';
        
        -- TRIGGER EMERGENCY ALERT TO RELATIVES
        INSERT INTO public.emergency_alerts (patient_id, alert_type, message)
        VALUES (NEW.patient_id, 'critical_event', 'Immediate attention required!');

    -- 4. Check for WARNING (The "Yellow" Zone)
    ELSIF NEW.heart_rate < 55 OR NEW.heart_rate > 110 OR 
          NEW.blood_oxygen < 94 OR 
          NEW.systolic_bp > 140 THEN
        v_status := 'warning';

    -- 5. Otherwise, it is NORMAL
    ELSE
        v_status := 'normal';
    END IF;

    -- Update the Data Store with the calculated status
    NEW.reading_status := v_status;

    RETURN NEW;
END;
$function$;