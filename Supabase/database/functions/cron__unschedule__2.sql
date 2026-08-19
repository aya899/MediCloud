-- =============================================================================
-- Function: cron.unschedule
-- =============================================================================

CREATE OR REPLACE FUNCTION cron.unschedule(job_name text)
 RETURNS boolean
 LANGUAGE c
 STRICT
AS '$libdir/pg_cron', $function$cron_unschedule_named$function$;

COMMENT ON FUNCTION cron.unschedule(job_name text) IS $$unschedule a pg_cron job$$;