-- =============================================================================
-- Function: public.q_browse_all_doctors
-- =============================================================================

CREATE OR REPLACE FUNCTION public.q_browse_all_doctors(p_search text DEFAULT NULL::text, p_page integer DEFAULT 1, p_page_size integer DEFAULT 25)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_rows        JSON;
    v_total       INT;
    v_offset      INT;
    v_search_like TEXT;
BEGIN
    IF NOT public.is_manager() THEN
        RETURN json_build_object(
            'success', FALSE,
            'error',   'unauthorized',
            'message', 'Only Health Analytics Managers can run this query.'
        );
    END IF;

    IF p_page IS NULL OR p_page < 1 THEN p_page := 1; END IF;
    IF p_page_size IS NULL OR p_page_size < 1 OR p_page_size > 100 THEN p_page_size := 25; END IF;
    v_offset := (p_page - 1) * p_page_size;

    v_search_like := CASE
        WHEN p_search IS NULL OR TRIM(p_search) = '' THEN NULL
        ELSE '%' || TRIM(p_search) || '%'
    END;

    SELECT COUNT(*) INTO v_total
    FROM public.doctors d
    WHERE (
        v_search_like IS NULL
        OR (d.first_name || ' ' || d.last_name) ILIKE v_search_like
        OR d.syndicate_number ILIKE v_search_like
        OR d.phone_number     ILIKE v_search_like
    );

    SELECT json_agg(row_to_json(t))
    INTO v_rows
    FROM (
        SELECT
            d.doctor_id::text                                   AS doctor_id,
            (d.first_name || ' ' || d.last_name)                AS doctor_name,
            d.syndicate_number                                  AS syndicate_number,
            COALESCE(sdl.specialization, '—')                   AS specialization,
            COALESCE(d.phone_number, '—')                       AS phone,
            COALESCE(h.name, '—')                               AS hospital,
            d.status                                            AS status,
            (
                SELECT COUNT(*) FROM public.patients pt
                WHERE pt.assigned_doctor_id = d.doctor_id
            )                                                    AS patient_count,
            to_char(d.created_at, 'YYYY-MM-DD')                 AS registered_at
        FROM public.doctors d
        LEFT JOIN public.hospitals             h   ON h.hospital_id = d.hospital_id
        LEFT JOIN public.syndicate_doctors_list sdl ON sdl.syndicate_number = d.syndicate_number
        WHERE (
            v_search_like IS NULL
            OR (d.first_name || ' ' || d.last_name) ILIKE v_search_like
            OR d.syndicate_number ILIKE v_search_like
            OR d.phone_number     ILIKE v_search_like
        )
        ORDER BY d.created_at DESC, d.first_name
        LIMIT p_page_size
        OFFSET v_offset
    ) t;

    RETURN json_build_object(
        'success',      TRUE,
        'query_code',   'browse_all_doctors',
        'query_title',  'All Registered Doctors',
        'generated_at', now(),
        'parameters',   json_build_object(
            'search',    p_search,
            'page',      p_page,
            'page_size', p_page_size
        ),
        'columns',      json_build_array(
            json_build_object('key', 'doctor_name',      'label', 'Doctor Name'),
            json_build_object('key', 'syndicate_number', 'label', 'Syndicate #'),
            json_build_object('key', 'specialization',   'label', 'Specialization'),
            json_build_object('key', 'phone',            'label', 'Phone'),
            json_build_object('key', 'hospital',         'label', 'Hospital'),
            json_build_object('key', 'status',           'label', 'Status'),
            json_build_object('key', 'patient_count',    'label', 'Patients'),
            json_build_object('key', 'registered_at',    'label', 'Registered')
        ),
        'rows',         COALESCE(v_rows, '[]'::json),
        'pagination',   json_build_object(
            'total_rows',  v_total,
            'page',        p_page,
            'page_size',   p_page_size,
            'total_pages', CEIL(v_total::numeric / p_page_size)::int
        ),
        'totals',       json_build_object(
            'doctor_name',      'Showing',
            'syndicate_number', p_page_size,
            'specialization',   'of',
            'phone',            v_total,
            'hospital',         NULL,
            'status',           NULL,
            'patient_count',    NULL,
            'registered_at',    NULL
        )
    );
END;
$function$;