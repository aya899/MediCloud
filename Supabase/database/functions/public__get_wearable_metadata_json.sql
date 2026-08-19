-- =============================================================================
-- Function: public.get_wearable_metadata_json
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_wearable_metadata_json(p_patient_id text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
BEGIN
    RETURN (
        SELECT json_build_object(
            'status', 'success',
            'data_type', 'Wearable Metadata',
            'device_info', json_build_object(
                'name', device_name,
                'model', model_number,
                'firmware', firmware_version,
                'battery_percentage', battery_level,
                'last_sync_time', last_sync
            )
        )
        FROM public.wearable_metadata
        WHERE patient_id = p_patient_id::UUID
        LIMIT 1
    );
END;
$function$;