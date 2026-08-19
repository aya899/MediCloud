-- =============================================================================
-- Function: public.manager_get_recipients
-- =============================================================================

CREATE OR REPLACE FUNCTION public.manager_get_recipients(p_role text, p_search text DEFAULT NULL::text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_rows        JSON;
    v_search_like TEXT;
BEGIN
    IF NOT public.is_manager() THEN
        RETURN json_build_object(
            'success', FALSE,
            'error',   'unauthorized',
            'message', 'Only Health Analytics Managers can run this query.'
        );
    END IF;

    IF p_role NOT IN ('patient', 'doctor', 'hospital') THEN
        RETURN json_build_object(
            'success', FALSE,
            'error',   'invalid_role',
            'message', 'Role must be one of: patient, doctor, hospital.'
        );
    END IF;

    v_search_like := CASE
        WHEN p_search IS NULL OR TRIM(p_search) = '' THEN NULL
        ELSE '%' || TRIM(p_search) || '%'
    END;

    IF p_role = 'patient' THEN
        SELECT json_agg(row_to_json(t) ORDER BY t.display_name)
        INTO v_rows
        FROM (
            SELECT
                p.id::text                               AS recipient_id,
                (p.first_name || ' ' || p.last_name)     AS display_name,
                p.national_id                            AS subtitle,
                COALESCE(p.phone_number, '—')            AS extra,
                COALESCE(p.phone_number, '—')            AS phone_number  
            FROM public.patients p
            WHERE (
                v_search_like IS NULL
                OR (p.first_name || ' ' || p.last_name) ILIKE v_search_like
                OR p.national_id   ILIKE v_search_like
                OR p.phone_number  ILIKE v_search_like
            )
            ORDER BY p.first_name, p.last_name
            LIMIT 200
        ) t;
    ELSIF p_role = 'doctor' THEN
        SELECT json_agg(row_to_json(t) ORDER BY t.display_name)
        INTO v_rows
        FROM (
            SELECT
                d.doctor_id::text                              AS recipient_id,
                ('Dr. ' || d.first_name || ' ' || d.last_name) AS display_name,
                d.syndicate_number                             AS subtitle,
                COALESCE(h.name, '—')                          AS extra,
                COALESCE(d.phone_number, '—')                  AS phone_number 
            FROM public.doctors d
            LEFT JOIN public.hospitals h ON h.hospital_id = d.hospital_id
            WHERE (
                v_search_like IS NULL
                OR (d.first_name || ' ' || d.last_name) ILIKE v_search_like
                OR d.syndicate_number ILIKE v_search_like
                OR h.name             ILIKE v_search_like
            )
            ORDER BY d.first_name, d.last_name
            LIMIT 200
        ) t;
    ELSE  -- hospital
        SELECT json_agg(row_to_json(t) ORDER BY t.display_name)
        INTO v_rows
        FROM (
            SELECT
                h.hospital_id          AS recipient_id,
                h.name                 AS display_name,
                COALESCE(h.city, '—')  AS subtitle,
                COALESCE(h.phone, '—') AS extra,
                COALESCE(h.phone, '—') AS phone_number  
            FROM public.hospitals h
            WHERE (
                v_search_like IS NULL
                OR h.name        ILIKE v_search_like
                OR h.city        ILIKE v_search_like
                OR h.hospital_id ILIKE v_search_like
            )
            ORDER BY h.name
            LIMIT 200
        ) t;
    END IF;

    RETURN json_build_object(
        'success',    TRUE,
        'role',       p_role,
        'search',     p_search,
        'recipients', COALESCE(v_rows, '[]'::json)  
    );
END;
$function$;