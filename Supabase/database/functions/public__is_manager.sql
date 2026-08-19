-- =============================================================================
-- Function: public.is_manager
-- =============================================================================

CREATE OR REPLACE FUNCTION public.is_manager()
 RETURNS boolean
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
BEGIN
    RETURN EXISTS (
        SELECT 1
        FROM public.managers m
        WHERE m.manager_id = auth.uid()
          AND m.is_active = TRUE
    );
END;
$function$;