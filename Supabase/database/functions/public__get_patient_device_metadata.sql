-- =============================================================================
-- Function: public.get_patient_device_metadata
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_patient_device_metadata(requested_patient_id uuid)
 RETURNS TABLE(patient_full_name text, device_name text, manufacturer text, model_number text, firmware_version text, mac_address text, current_status device_status, last_sync timestamp with time zone)
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
BEGIN
    RETURN QUERY
    SELECT 
        (p.first_name || ' ' || p.last_name) AS patient_full_name,
        wd.device_name,
        wd.manufacturer,
        wd.model_number,
        wd.firmware_version,
        wd.mac_address,
        wd.status,
        wd.last_sync_at
    FROM public.wearable_devices wd
    JOIN public.patients p ON wd.patient_id = p.id
    WHERE wd.patient_id = requested_patient_id;
END;
$function$;