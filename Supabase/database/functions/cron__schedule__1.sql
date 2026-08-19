-- =============================================================================
-- Function: cron.schedule
-- =============================================================================

CREATE OR REPLACE FUNCTION cron.schedule(schedule text, command text)
 RETURNS bigint
 LANGUAGE c
 STRICT
AS '$libdir/pg_cron', $function$cron_schedule$function$;

COMMENT ON FUNCTION cron.schedule(schedule text, command text) IS $$schedule a pg_cron job$$;