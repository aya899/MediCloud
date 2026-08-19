-- =============================================================================
-- Function: extensions.http_post
-- =============================================================================

CREATE OR REPLACE FUNCTION extensions.http_post(uri character varying, content character varying, content_type character varying)
 RETURNS http_response
 LANGUAGE sql
AS $function$ SELECT extensions.http(('POST', $1, NULL, $3, $2)::extensions.http_request) $function$;