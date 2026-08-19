-- =============================================================================
-- Function: extensions.http_head
-- =============================================================================

CREATE OR REPLACE FUNCTION extensions.http_head(uri character varying)
 RETURNS http_response
 LANGUAGE sql
AS $function$ SELECT extensions.http(('HEAD', $1, NULL, NULL, NULL)::extensions.http_request) $function$;