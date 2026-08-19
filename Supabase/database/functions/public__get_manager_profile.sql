-- =============================================================================
-- Function: public.get_manager_profile
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_manager_profile()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_profile JSON;
BEGIN
    IF NOT public.is_manager() THEN
        RETURN json_build_object(
            'success', FALSE,
            'error',   'unauthorized',
            'message', 'Only Health Analytics Managers can access this resource.'
        );
    END IF;

    SELECT json_build_object(
        'manager_id',   m.manager_id,
        'full_name',    m.full_name,
        'email',        m.email,
        'phone',        m.phone,
        'organization', m.organization,
        'photo_url',    m.photo_url,
        'bio',          m.bio,
        'created_at',   m.created_at
    )
    INTO v_profile
    FROM public.managers m
    WHERE m.manager_id = auth.uid();

    RETURN json_build_object(
        'success', TRUE,
        'data',    v_profile
    );
END;
$function$;