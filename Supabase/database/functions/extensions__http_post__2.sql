-- =============================================================================
-- Function: extensions.http_post
-- =============================================================================

CREATE OR REPLACE FUNCTION extensions.http_post(uri character varying, data jsonb)
 RETURNS http_response
 LANGUAGE sql
AS $function$
        SELECT extensions.http(('POST', $1, NULL, 'application/x-www-form-urlencoded', extensions.urlencode($2))::extensions.http_request)
    $function$;