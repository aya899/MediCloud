-- =============================================================================
-- Function: net.worker_restart
-- =============================================================================

CREATE OR REPLACE FUNCTION net.worker_restart()
 RETURNS boolean
 LANGUAGE c
AS 'pg_net', $function$worker_restart$function$;