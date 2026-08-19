-- =============================================================================
-- Function: extensions.http
-- =============================================================================

CREATE OR REPLACE FUNCTION extensions.http(request http_request)
 RETURNS http_response
 LANGUAGE c
AS '$libdir/http', $function$http_request$function$;