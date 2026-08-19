-- =============================================================================
-- Function: public.job_hospital_patient_statistics
-- =============================================================================

CREATE OR REPLACE FUNCTION public.job_hospital_patient_statistics()
 RETURNS void
 LANGUAGE plpgsql
AS $function$
DECLARE
  v_hospital RECORD;
  v_service_key TEXT;
BEGIN
  SELECT decrypted_secret INTO v_service_key FROM vault.decrypted_secrets WHERE name = 'service_role_key' LIMIT 1;
  IF v_service_key IS NULL THEN
    v_service_key := current_setting('app.settings.service_role_key', true);
  END IF;

  FOR v_hospital IN SELECT hospital_id FROM public.hospitals LOOP
    PERFORM net.http_get(
      url := 'https://bbqgvoxvrojhcykbrvcn.supabase.co/functions/v1/hospital-patient-statistics?hospital_id=' || v_hospital.hospital_id || '&pdf=true',
      headers := jsonb_build_object('Authorization', 'Bearer ' || v_service_key),
      timeout_milliseconds := 30000
    );
  END LOOP;
END;
$function$;