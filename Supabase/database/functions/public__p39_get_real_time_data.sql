-- =============================================================================
-- Function: public.p39_get_real_time_data
-- =============================================================================

CREATE OR REPLACE PROCEDURE public.p39_get_real_time_data(IN p_device_id uuid, IN p_patient_id uuid, IN p_heart_rate integer, IN p_oxygen double precision)
 LANGUAGE plpgsql
AS $procedure$
BEGIN
    -- This process "Sends" the data to the Data Store
    INSERT INTO public.heart_health_readings (device_id, patient_id, heart_rate, blood_oxygen)
    VALUES (p_device_id, p_patient_id, p_heart_rate, p_oxygen);
END;
$procedure$;