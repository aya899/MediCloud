-- =============================================================================
-- Function: extensions.http_reset_curlopt
-- =============================================================================

CREATE OR REPLACE FUNCTION extensions.http_reset_curlopt()
 RETURNS boolean
 LANGUAGE c
AS '$libdir/http', $function$http_reset_curlopt$function$;