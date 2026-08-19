-- =============================================================================
-- Function: extensions.http_header
-- =============================================================================

CREATE OR REPLACE FUNCTION extensions.http_header(field character varying, value character varying)
 RETURNS http_header
 LANGUAGE sql
AS $function$ SELECT $1, $2 $function$;