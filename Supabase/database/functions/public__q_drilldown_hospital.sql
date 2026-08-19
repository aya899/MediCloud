-- =============================================================================
-- Function: public.q_drilldown_hospital
-- =============================================================================

CREATE OR REPLACE FUNCTION public.q_drilldown_hospital(p_hospital_id text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_overview      JSON;
    v_doctors       JSON;
    v_visits        JSON;
    v_kpis          JSON;
    v_hospital_name TEXT;
BEGIN
    IF NOT public.is_manager() THEN
        RETURN json_build_object(
            'success', FALSE,
            'error',   'unauthorized',
            'message', 'Only Health Analytics Managers can run this query.'
        );
    END IF;

    IF NOT EXISTS (SELECT 1 FROM public.hospitals WHERE hospital_id = p_hospital_id) THEN
        RETURN json_build_object(
            'success', FALSE,
            'error',   'not_found',
            'message', 'Hospital not found.'
        );
    END IF;

    SELECT name INTO v_hospital_name FROM public.hospitals WHERE hospital_id = p_hospital_id;

    -- Section 1: Overview
    SELECT json_build_object(
        'rows', json_build_array(
            json_build_object('field', 'Hospital ID',  'value', h.hospital_id),
            json_build_object('field', 'Name',         'value', h.name),
            json_build_object('field', 'Address',      'value', COALESCE(h.address, '—')),
            json_build_object('field', 'City',         'value', COALESCE(h.city, '—')),
            json_build_object('field', 'Phone',        'value', COALESCE(h.phone, '—')),
            json_build_object('field', 'Email',        'value', COALESCE(h.email, '—')),
            json_build_object('field', 'Description',  'value', COALESCE(h.description, '—'))
        )
    )
    INTO v_overview
    FROM public.hospitals h
    WHERE h.hospital_id = p_hospital_id;

    -- Section 2: Doctors at this hospital
    SELECT json_build_object(
        'rows', COALESCE(json_agg(row_to_json(t) ORDER BY t.doctor_name), '[]'::json)
    )
    INTO v_doctors
    FROM (
        SELECT
            (d.first_name || ' ' || d.last_name)              AS doctor_name,
            d.syndicate_number                                AS syndicate_number,
            COALESCE(sdl.specialization, '—')                 AS specialization,
            d.status                                          AS status,
            (
                SELECT COUNT(*) FROM public.patients pt
                WHERE pt.assigned_doctor_id = d.doctor_id
            )                                                  AS patient_count
        FROM public.doctors d
        LEFT JOIN public.syndicate_doctors_list sdl ON sdl.syndicate_number = d.syndicate_number
        WHERE d.hospital_id = p_hospital_id
    ) t;

    -- Section 3: Recent Hospital Visits
    SELECT json_build_object(
        'rows', COALESCE(json_agg(row_to_json(t) ORDER BY t.visit_date DESC), '[]'::json)
    )
    INTO v_visits
    FROM (
        SELECT
            to_char(hv.created_at, 'YYYY-MM-DD HH24:MI')        AS visit_date,
            (p.first_name || ' ' || p.last_name)                AS patient,
            COALESCE((d.first_name || ' ' || d.last_name), '—') AS doctor,
            hv.status                                            AS status
        FROM public.hospital_visits hv
        JOIN public.patients      p  ON p.id = hv.patient_id
        LEFT JOIN public.doctors  d  ON d.doctor_id = hv.doctor_id
        WHERE hv.hospital_id = p_hospital_id
        ORDER BY hv.created_at DESC
        LIMIT 15
    ) t;

    -- Section 4: KPIs
    SELECT json_build_object(
        'rows', json_build_array(
            json_build_object('metric', 'Total Registered Patients', 'value',
                (SELECT COUNT(*) FROM public.patients p WHERE p.assigned_hospital_id = p_hospital_id)),
            json_build_object('metric', 'Total Doctors', 'value',
                (SELECT COUNT(*) FROM public.doctors d WHERE d.hospital_id = p_hospital_id)),
            json_build_object('metric', 'Active Doctors', 'value',
                (SELECT COUNT(*) FROM public.doctors d WHERE d.hospital_id = p_hospital_id AND d.status IN ('active', 'approved'))),
            json_build_object('metric', 'Total Visits (All Time)', 'value',
                (SELECT COUNT(*) FROM public.hospital_visits hv WHERE hv.hospital_id = p_hospital_id)),
            json_build_object('metric', 'Active Visits', 'value',
                (SELECT COUNT(*) FROM public.hospital_visits hv
                 WHERE hv.hospital_id = p_hospital_id
                   AND hv.status NOT IN ('discharged', 'admitted_inpatient', 'transferred', 'cancelled'))),
            json_build_object('metric', 'Pending Join Requests', 'value',
                (SELECT COUNT(*) FROM public.hospital_join_requests hr
                 WHERE hr.hospital_id = p_hospital_id AND hr.status = 'pending')),
            json_build_object('metric', 'Lab Results Uploaded (30d)', 'value',
                (SELECT COUNT(*) FROM public.lab_results lr
                 WHERE lr.hospital_id = p_hospital_id
                   AND lr.created_at >= (now() - INTERVAL '30 days')))
        )
    )
    INTO v_kpis;

    RETURN json_build_object(
        'success',      TRUE,
        'query_code',   'drilldown_hospital',
        'query_title',  'Hospital Profile — ' || v_hospital_name,
        'generated_at', now(),
        'parameters',   json_build_object('hospital_id', p_hospital_id),
        'is_drilldown', TRUE,
        'sections',     json_build_array(
            json_build_object(
                'title',   'Overview',
                'columns', json_build_array(
                    json_build_object('key', 'field', 'label', 'Field'),
                    json_build_object('key', 'value', 'label', 'Value')
                ),
                'rows',    v_overview->'rows'
            ),
            json_build_object(
                'title',   'Doctors at This Hospital',
                'columns', json_build_array(
                    json_build_object('key', 'doctor_name',      'label', 'Doctor'),
                    json_build_object('key', 'syndicate_number', 'label', 'Syndicate #'),
                    json_build_object('key', 'specialization',   'label', 'Specialization'),
                    json_build_object('key', 'status',           'label', 'Status'),
                    json_build_object('key', 'patient_count',    'label', 'Patients')
                ),
                'rows',    v_doctors->'rows'
            ),
            json_build_object(
                'title',   'Recent Hospital Visits (Last 15)',
                'columns', json_build_array(
                    json_build_object('key', 'visit_date', 'label', 'Date'),
                    json_build_object('key', 'patient',    'label', 'Patient'),
                    json_build_object('key', 'doctor',     'label', 'Doctor'),
                    json_build_object('key', 'status',     'label', 'Status')
                ),
                'rows',    v_visits->'rows'
            ),
            json_build_object(
                'title',   'Hospital KPIs',
                'columns', json_build_array(
                    json_build_object('key', 'metric', 'label', 'Metric'),
                    json_build_object('key', 'value',  'label', 'Value')
                ),
                'rows',    v_kpis->'rows'
            )
        )
    );
END;
$function$;