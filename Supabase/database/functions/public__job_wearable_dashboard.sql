-- =============================================================================
-- Function: public.job_wearable_dashboard
-- =============================================================================

CREATE OR REPLACE FUNCTION public.job_wearable_dashboard()
 RETURNS void
 LANGUAGE plpgsql
AS $function$
DECLARE
  v_patient RECORD;
  v_service_key TEXT;
BEGIN
  SELECT decrypted_secret INTO v_service_key FROM vault.decrypted_secrets WHERE name = 'service_role_key' LIMIT 1;
  IF v_service_key IS NULL THEN
    v_service_key := current_setting('app.settings.service_role_key', true);
  END IF;

  FOR v_patient IN SELECT DISTINCT patient_id FROM public.wearable_devices LOOP
    PERFORM net.http_get(
      url := 'https://bbqgvoxvrojhcykbrvcn.supabase.co/functions/v1/wearable-device-dashboard?patient_id=' || v_patient.patient_id || '&pdf=true',
      headers := jsonb_build_object('Authorization', 'Bearer ' || v_service_key),
      timeout_milliseconds := 60000
    );
  END LOOP;
END;
$function$;