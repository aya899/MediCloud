-- =============================================================================
-- Function: extensions.http_set_curlopt
-- =============================================================================

CREATE OR REPLACE FUNCTION extensions.http_set_curlopt(curlopt character varying, value character varying)
 RETURNS boolean
 LANGUAGE c
AS '$libdir/http', $function$http_set_curlopt$function$;