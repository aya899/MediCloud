-- =============================================================================
-- Function: auth.email
-- =============================================================================

CREATE OR REPLACE FUNCTION auth.email()
 RETURNS text
 LANGUAGE sql
 STABLE
AS $function$
  select 
  coalesce(
    nullif(current_setting('request.jwt.claim.email', true), ''),
    (nullif(current_setting('request.jwt.claims', true), '')::jsonb ->> 'email')
  )::text
$function$;

COMMENT ON FUNCTION auth.email() IS $$Deprecated. Use auth.jwt() -> 'email' instead.$$;