-- =============================================================================
-- Function: cron.alter_job
-- =============================================================================

CREATE OR REPLACE FUNCTION cron.alter_job(job_id bigint, schedule text DEFAULT NULL::text, command text DEFAULT NULL::text, database text DEFAULT NULL::text, username text DEFAULT NULL::text, active boolean DEFAULT NULL::boolean)
 RETURNS void
 LANGUAGE c
AS '$libdir/pg_cron', $function$cron_alter_job$function$;

COMMENT ON FUNCTION cron.alter_job(job_id bigint, schedule text, command text, database text, username text, active boolean) IS $$Alter the job identified by job_id. Any option left as NULL will not be modified.$$;