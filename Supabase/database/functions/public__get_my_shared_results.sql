-- =============================================================================
-- Function: public.get_my_shared_results
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_my_shared_results(p_unread_only boolean DEFAULT false, p_limit integer DEFAULT 50)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_caller_id    UUID;
    v_caller_role  TEXT;
    v_hospital_id  TEXT;
    v_rows         JSON;
    v_total        INT;
    v_unread       INT;
BEGIN
    v_caller_id := auth.uid();

    IF v_caller_id IS NULL THEN
        RETURN json_build_object(
            'success', FALSE,
            'error',   'unauthorized',
            'message', 'Authentication required.'
        );
    END IF;

    -- Sanitize limit
    IF p_limit IS NULL OR p_limit <= 0 OR p_limit > 200 THEN
        p_limit := 50;
    END IF;

    -- Detect caller role
    IF EXISTS (SELECT 1 FROM public.patients WHERE id = v_caller_id) THEN
        v_caller_role := 'patient';
    ELSIF EXISTS (SELECT 1 FROM public.doctors WHERE doctor_id = v_caller_id) THEN
        v_caller_role := 'doctor';
    ELSE
        SELECT hospital_id INTO v_hospital_id
        FROM public.hospitals
        WHERE auth_id = v_caller_id;

        IF v_hospital_id IS NOT NULL THEN
            v_caller_role := 'hospital';
        END IF;
    END IF;

    IF v_caller_role IS NULL THEN
        RETURN json_build_object(
            'success', FALSE,
            'error',   'invalid_role',
            'message', 'Caller is not a patient, doctor, or hospital.'
        );
    END IF;

    -- Get total + unread counts
    SELECT
        COUNT(*),
        COUNT(*) FILTER (WHERE is_read = FALSE)
    INTO v_total, v_unread
    FROM public.shared_query_results sqr
    WHERE sqr.recipient_role = v_caller_role
      AND sqr.recipient_id = CASE
            WHEN v_caller_role = 'hospital' THEN v_hospital_id
            ELSE v_caller_id::text
          END;

    -- Fetch the inbox list
    SELECT json_agg(row_to_json(t) ORDER BY t.sent_at DESC)
    INTO v_rows
    FROM (
        SELECT
            sqr.share_id,
            sqr.query_code,
            sqr.query_title,
            sqr.message,
            sqr.is_read,
            to_char(sqr.sent_at, 'YYYY-MM-DD HH24:MI') AS sent_at,
            CASE WHEN sqr.read_at IS NOT NULL
                 THEN to_char(sqr.read_at, 'YYYY-MM-DD HH24:MI')
                 ELSE NULL
            END                                         AS read_at,
            COALESCE(m.full_name, '—')                  AS sender_name,
            COALESCE(m.organization, '—')               AS sender_organization
        FROM public.shared_query_results sqr
        LEFT JOIN public.managers m ON m.manager_id = sqr.manager_id
        WHERE sqr.recipient_role = v_caller_role
          AND sqr.recipient_id = CASE
                WHEN v_caller_role = 'hospital' THEN v_hospital_id
                ELSE v_caller_id::text
              END
          AND (NOT p_unread_only OR sqr.is_read = FALSE)
        ORDER BY sqr.sent_at DESC
        LIMIT p_limit
    ) t;

    RETURN json_build_object(
        'success',     TRUE,
        'role',        v_caller_role,
        'total',       v_total,
        'unread',      v_unread,
        'shown',       COALESCE(json_array_length(v_rows), 0),
        'shares',      COALESCE(v_rows, '[]'::json)
    );
END;
$function$;