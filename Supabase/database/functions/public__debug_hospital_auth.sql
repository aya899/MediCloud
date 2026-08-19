-- =============================================================================
-- Function: public.debug_hospital_auth
-- =============================================================================

CREATE OR REPLACE FUNCTION public.debug_hospital_auth()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_uid UUID;
    v_role TEXT;
    v_hospital_id TEXT;
BEGIN
    v_uid := auth.uid();

    -- Get role from profiles
    SELECT role::text INTO v_role
    FROM profiles
    WHERE id = v_uid;

    -- Try to find hospital_id
    SELECT hospital_id INTO v_hospital_id
    FROM hospitals
    WHERE hospital_id = v_uid::text;

    RETURN json_build_object(
        'auth_uid', v_uid,
        'profile_role', v_role,
        'hospital_id_match', v_hospital_id,
        'all_hospital_ids', (
            SELECT COALESCE(json_agg(json_build_object(
                'hospital_id', h.hospital_id,
                'name', h.name
            )), '[]'::json)
            FROM hospitals h
        )
    );
END;
$function$;