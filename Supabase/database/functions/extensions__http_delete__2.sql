-- =============================================================================
-- Function: extensions.http_delete
-- =============================================================================

CREATE OR REPLACE FUNCTION extensions.http_delete(uri character varying)
 RETURNS http_response
 LANGUAGE sql
AS $function$ SELECT extensions.http(('DELETE', $1, NULL, NULL, NULL)::extensions.http_request) $function$;