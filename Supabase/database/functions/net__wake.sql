-- =============================================================================
-- Function: net.wake
-- =============================================================================

CREATE OR REPLACE FUNCTION net.wake()
 RETURNS void
 LANGUAGE c
AS 'pg_net', $function$wake$function$;