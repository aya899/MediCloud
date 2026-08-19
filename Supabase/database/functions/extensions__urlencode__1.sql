-- =============================================================================
-- Function: extensions.urlencode
-- =============================================================================

CREATE OR REPLACE FUNCTION extensions.urlencode(string bytea)
 RETURNS text
 LANGUAGE c
 IMMUTABLE STRICT
AS '$libdir/http', $function$urlencode$function$;