-- =============================================================================
-- Function: auth.uid
-- =============================================================================

CREATE OR REPLACE FUNCTION auth.uid()
 RETURNS uuid
 LANGUAGE sql
 STABLE
AS $function$
  select 
  coalesce(
    nullif(current_setting('request.jwt.claim.sub', true), ''),
    (nullif(current_setting('request.jwt.claims', true), '')::jsonb ->> 'sub')
  )::uuid
$function$;

COMMENT ON FUNCTION auth.uid() IS $$Deprecated. Use auth.jwt() -> 'sub' instead.$$;