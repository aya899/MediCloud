-- =============================================================================
-- Function: cron.schedule
-- =============================================================================

CREATE OR REPLACE FUNCTION cron.schedule(job_name text, schedule text, command text)
 RETURNS bigint
 LANGUAGE c
AS '$libdir/pg_cron', $function$cron_schedule_named$function$;

COMMENT ON FUNCTION cron.schedule(job_name text, schedule text, command text) IS $$schedule a pg_cron job$$;