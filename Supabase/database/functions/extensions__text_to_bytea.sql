-- =============================================================================
-- Function: extensions.text_to_bytea
-- =============================================================================

CREATE OR REPLACE FUNCTION extensions.text_to_bytea(data text)
 RETURNS bytea
 LANGUAGE c
 IMMUTABLE STRICT
AS '$libdir/http', $function$text_to_bytea$function$;