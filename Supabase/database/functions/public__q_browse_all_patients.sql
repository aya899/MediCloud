-- =============================================================================
-- Function: public.q_browse_all_patients
-- =============================================================================

CREATE OR REPLACE FUNCTION public.q_browse_all_patients(p_search text DEFAULT NULL::text, p_page integer DEFAULT 1, p_page_size integer DEFAULT 25)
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

    -- Sanitize pagination params
    IF p_page IS NULL OR p_page < 1 THEN p_page := 1; END IF;
    IF p_page_size IS NULL OR p_page_size < 1 OR p_page_size > 100 THEN p_page_size := 25; END IF;
    v_offset := (p_page - 1) * p_page_size;

    v_search_like := CASE
        WHEN p_search IS NULL OR TRIM(p_search) = '' THEN NULL
        ELSE '%' || TRIM(p_search) || '%'
    END;

    -- Count total matching rows
    SELECT COUNT(*) INTO v_total
    FROM public.patients p
    WHERE (
        v_search_like IS NULL
        OR (p.first_name || ' ' || p.last_name) ILIKE v_search_like
        OR p.national_id  ILIKE v_search_like
        OR p.phone_number ILIKE v_search_like
    );

    -- Fetch the page
    SELECT json_agg(row_to_json(t))
    INTO v_rows
    FROM (
        SELECT
            p.id::text                                          AS patient_id,
            (p.first_name || ' ' || p.last_name)                AS patient_name,
            p.national_id                                       AS national_id,
            EXTRACT(YEAR FROM AGE(p.birth_date))::int           AS age,
            p.gender::text                                      AS gender,
            COALESCE(p.phone_number, '—')                       AS phone,
            COALESCE(h.name, '—')                               AS hospital,
            COALESCE((d.first_name || ' ' || d.last_name), '—') AS doctor,
            (
                COALESCE(p.has_diabetes::int, 0) +
                COALESCE(p.has_hypertension::int, 0) +
                COALESCE(p.is_smoker::int, 0)
            )                                                    AS comorbidities,
            to_char(p.created_at, 'YYYY-MM-DD')                 AS registered_at
        FROM public.patients p
        LEFT JOIN public.hospitals h ON h.hospital_id = p.assigned_hospital_id
        LEFT JOIN public.doctors   d ON d.doctor_id   = p.assigned_doctor_id
        WHERE (
            v_search_like IS NULL
            OR (p.first_name || ' ' || p.last_name) ILIKE v_search_like
            OR p.national_id  ILIKE v_search_like
            OR p.phone_number ILIKE v_search_like
        )
        ORDER BY p.created_at DESC, p.first_name
        LIMIT p_page_size
        OFFSET v_offset
    ) t;

    RETURN json_build_object(
        'success',      TRUE,
        'query_code',   'browse_all_patients',
        'query_title',  'All Registered Patients',
        'generated_at', now(),
        'parameters',   json_build_object(
            'search',    p_search,
            'page',      p_page,
            'page_size', p_page_size
        ),
        'columns',      json_build_array(
            json_build_object('key', 'patient_name',  'label', 'Patient Name'),
            json_build_object('key', 'national_id',   'label', 'National ID'),
            json_build_object('key', 'age',           'label', 'Age'),
            json_build_object('key', 'gender',        'label', 'Gender'),
            json_build_object('key', 'phone',         'label', 'Phone'),
            json_build_object('key', 'hospital',      'label', 'Hospital'),
            json_build_object('key', 'doctor',        'label', 'Doctor'),
            json_build_object('key', 'comorbidities', 'label', 'Risk Factors'),
            json_build_object('key', 'registered_at', 'label', 'Registered')
        ),
        'rows',         COALESCE(v_rows, '[]'::json),
        'pagination',   json_build_object(
            'total_rows',  v_total,
            'page',        p_page,
            'page_size',   p_page_size,
            'total_pages', CEIL(v_total::numeric / p_page_size)::int
        ),
        'totals',       json_build_object(
            'patient_name',  'Showing',
            'national_id',   p_page_size,
            'age',           'of',
            'gender',        v_total,
            'phone',         NULL,
            'hospital',      NULL,
            'doctor',        NULL,
            'comorbidities', NULL,
            'registered_at', NULL
        )
    );
END;
$function$;