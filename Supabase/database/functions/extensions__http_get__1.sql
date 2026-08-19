-- =============================================================================
-- Function: extensions.http_get
-- =============================================================================

CREATE OR REPLACE FUNCTION extensions.http_get(uri character varying, data jsonb)
 RETURNS http_response
 LANGUAGE sql
AS $function$
        SELECT extensions.http(('GET', $1 || '?' || extensions.urlencode($2), NULL, NULL, NULL)::extensions.http_request)
    $function$;