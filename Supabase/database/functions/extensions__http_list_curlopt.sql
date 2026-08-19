-- =============================================================================
-- Function: extensions.http_list_curlopt
-- =============================================================================

CREATE OR REPLACE FUNCTION extensions.http_list_curlopt()
 RETURNS TABLE(curlopt text, value text)
 LANGUAGE c
AS '$libdir/http', $function$http_list_curlopt$function$;