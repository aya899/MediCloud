-- =============================================================================
-- Function: public.q_browse_all_hospitals
-- =============================================================================

CREATE OR REPLACE FUNCTION public.q_browse_all_hospitals(p_search text DEFAULT NULL::text, p_page integer DEFAULT 1, p_page_size integer DEFAULT 25)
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
    FROM public.hospitals h
    WHERE (
        v_search_like IS NULL
        OR h.name        ILIKE v_search_like
        OR h.city        ILIKE v_search_like
        OR h.hospital_id ILIKE v_search_like
    );

    SELECT json_agg(row_to_json(t))
    INTO v_rows
    FROM (
        SELECT
            h.hospital_id                                       AS hospital_id,
            h.name                                              AS hospital_name,
            COALESCE(h.city,    '—')                            AS city,
            COALESCE(h.phone,   '—')                            AS phone,
            COALESCE(h.email,   '—')                            AS email,
            (
                SELECT COUNT(*) FROM public.patients p
                WHERE p.assigned_hospital_id = h.hospital_id
            )                                                    AS patient_count,
            (
                SELECT COUNT(*) FROM public.doctors d
                WHERE d.hospital_id = h.hospital_id
            )                                                    AS doctor_count,
            (
                SELECT COUNT(*) FROM public.hospital_visits hv
                WHERE hv.hospital_id = h.hospital_id
                  AND hv.status NOT IN ('discharged', 'admitted_inpatient', 'transferred', 'cancelled')
            )                                                    AS active_visits
        FROM public.hospitals h
        WHERE (
            v_search_like IS NULL
            OR h.name        ILIKE v_search_like
            OR h.city        ILIKE v_search_like
            OR h.hospital_id ILIKE v_search_like
        )
        ORDER BY h.name
        LIMIT p_page_size
        OFFSET v_offset
    ) t;

    RETURN json_build_object(
        'success',      TRUE,
        'query_code',   'browse_all_hospitals',
        'query_title',  'All Registered Hospitals',
        'generated_at', now(),
        'parameters',   json_build_object(
            'search',    p_search,
            'page',      p_page,
            'page_size', p_page_size
        ),
        'columns',      json_build_array(
            json_build_object('key', 'hospital_id',   'label', 'Hospital ID'),
            json_build_object('key', 'hospital_name', 'label', 'Name'),
            json_build_object('key', 'city',          'label', 'City'),
            json_build_object('key', 'phone',         'label', 'Phone'),
            json_build_object('key', 'email',         'label', 'Email'),
            json_build_object('key', 'patient_count', 'label', 'Patients'),
            json_build_object('key', 'doctor_count',  'label', 'Doctors'),
            json_build_object('key', 'active_visits', 'label', 'Active Visits')
        ),
        'rows',         COALESCE(v_rows, '[]'::json),
        'pagination',   json_build_object(
            'total_rows',  v_total,
            'page',        p_page,
            'page_size',   p_page_size,
            'total_pages', CEIL(v_total::numeric / p_page_size)::int
        ),
        'totals',       json_build_object(
            'hospital_id',   'Showing',
            'hospital_name', p_page_size,
            'city',          'of',
            'phone',         v_total,
            'email',         NULL,
            'patient_count', NULL,
            'doctor_count',  NULL,
            'active_visits', NULL
        )
    );
END;
$function$;