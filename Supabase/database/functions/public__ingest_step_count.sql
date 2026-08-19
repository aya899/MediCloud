-- =============================================================================
-- Function: public.ingest_step_count
-- =============================================================================

CREATE OR REPLACE FUNCTION public.ingest_step_count(p_device_id uuid, p_step_count integer)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    v_patient_id UUID;
BEGIN
    -- Look up the patient linked to this device
    SELECT patient_id INTO v_patient_id
    FROM wearable_devices
    WHERE device_id = p_device_id
      AND status = 'online';

    IF v_patient_id IS NULL THEN
        RETURN json_build_object(
            'success', false,
            'error', 'device_not_found'
        );
    END IF;

    -- Upsert today's step count
    INSERT INTO step_counts (device_id, patient_id, step_count, recorded_date, updated_at)
    VALUES (p_device_id, v_patient_id, p_step_count, CURRENT_DATE, NOW())
    ON CONFLICT (device_id, recorded_date)
    DO UPDATE SET
        step_count = EXCLUDED.step_count,
        updated_at = NOW();

    RETURN json_build_object('success', true);
END;
$function$;