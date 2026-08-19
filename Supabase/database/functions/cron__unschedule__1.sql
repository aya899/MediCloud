-- =============================================================================
-- Function: cron.unschedule
-- =============================================================================

CREATE OR REPLACE FUNCTION cron.unschedule(job_id bigint)
 RETURNS boolean
 LANGUAGE c
 STRICT
AS '$libdir/pg_cron', $function$cron_unschedule$function$;

COMMENT ON FUNCTION cron.unschedule(job_id bigint) IS $$unschedule a pg_cron job$$;