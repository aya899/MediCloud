-- =============================================================================
-- Function: cron.job_cache_invalidate
-- =============================================================================

CREATE OR REPLACE FUNCTION cron.job_cache_invalidate()
 RETURNS trigger
 LANGUAGE c
AS '$libdir/pg_cron', $function$cron_job_cache_invalidate$function$;

COMMENT ON FUNCTION cron.job_cache_invalidate() IS $$invalidate job cache$$;