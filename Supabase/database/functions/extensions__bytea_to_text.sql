-- =============================================================================
-- Function: extensions.bytea_to_text
-- =============================================================================

CREATE OR REPLACE FUNCTION extensions.bytea_to_text(data bytea)
 RETURNS text
 LANGUAGE c
 IMMUTABLE STRICT
AS '$libdir/http', $function$bytea_to_text$function$;