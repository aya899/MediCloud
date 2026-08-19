-- =============================================================================
-- Function: public.job_population_health_report
-- =============================================================================

CREATE OR REPLACE FUNCTION public.job_population_health_report()
 RETURNS void
 LANGUAGE plpgsql
AS $function$
DECLARE
  v_service_key TEXT;
BEGIN
  SELECT decrypted_secret INTO v_service_key FROM vault.decrypted_secrets WHERE name = 'service_role_key' LIMIT 1;
  IF v_service_key IS NULL THEN
    v_service_key := current_setting('app.settings.service_role_key', true);
  END IF;

  PERFORM net.http_get(
    url := 'https://bbqgvoxvrojhcykbrvcn.supabase.co/functions/v1/population-health-report?pdf=true',
    headers := jsonb_build_object('Authorization', 'Bearer ' || v_service_key),
    timeout_milliseconds := 30000
  );
END;
$function$;