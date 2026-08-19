-- =============================================================================
-- Function: extensions.urlencode
-- =============================================================================

CREATE OR REPLACE FUNCTION extensions.urlencode(data jsonb)
 RETURNS text
 LANGUAGE c
 IMMUTABLE STRICT
AS '$libdir/http', $function$urlencode_jsonb$function$;