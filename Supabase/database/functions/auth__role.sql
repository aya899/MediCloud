-- =============================================================================
-- Function: auth.role
-- =============================================================================

CREATE OR REPLACE FUNCTION auth.role()
 RETURNS text
 LANGUAGE sql
 STABLE
AS $function$
  select 
  coalesce(
    nullif(current_setting('request.jwt.claim.role', true), ''),
    (nullif(current_setting('request.jwt.claims', true), '')::jsonb ->> 'role')
  )::text
$function$;

COMMENT ON FUNCTION auth.role() IS $$Deprecated. Use auth.jwt() -> 'role' instead.$$;