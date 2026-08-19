-- =============================================================================
-- Function: extensions.urlencode
-- =============================================================================

CREATE OR REPLACE FUNCTION extensions.urlencode(string character varying)
 RETURNS text
 LANGUAGE c
 IMMUTABLE STRICT
AS '$libdir/http', $function$urlencode$function$;