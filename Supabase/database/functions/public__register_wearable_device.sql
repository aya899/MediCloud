-- =============================================================================
-- Function: public.register_wearable_device
-- =============================================================================

CREATE OR REPLACE FUNCTION public.register_wearable_device(p_device_name text, p_manufacturer text DEFAULT NULL::text, p_model_number text DEFAULT NULL::text, p_mac_address text DEFAULT NULL::text, p_firmware_version text DEFAULT NULL::text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE v_device_id UUID ; v_existing UUID ;
BEGIN 
  --check if the patient already has a device 
  SELECT device_id INTO v_existing 
  FROM wearable_devices
  WHERE patient_id = auth.uid()
  LIMIT 1;

  IF v_existing IS NOT NULL THEN 
    RETURN json_build_object(
          'success', false, 
          'error', 'You already have a registered device',
          'device_id', v_existing
        );
  END IF;
      INSERT INTO wearable_devices(
        patient_id, device_name, manufacturer,
        model_number, mac_address, firmware_version
    ) VALUES (
        auth.uid(), p_device_name, p_manufacturer,
        p_model_number, p_mac_address, p_firmware_version
    ) RETURNING device_id INTO v_device_id;

    RETURN json_build_object('success', true, 'device_id', v_device_id);
END;
$function$;