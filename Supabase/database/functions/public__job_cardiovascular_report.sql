-- =============================================================================
-- Function: public.job_cardiovascular_report
-- =============================================================================

CREATE OR REPLACE FUNCTION public.job_cardiovascular_report()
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

  PERFORM net.http_post(
    url := 'https://bbqgvoxvrojhcykbrvcn.supabase.co/functions/v1/cardiovascular-report',
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'Authorization', 'Bearer ' || v_service_key
    ),
    body := '{}'::jsonb,
    timeout_milliseconds := 60000
  );
END;
$function$;