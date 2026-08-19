-- =============================================================================
-- Function: public.q_drilldown_doctor
-- =============================================================================

CREATE OR REPLACE FUNCTION public.q_drilldown_doctor(p_doctor_id uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_profile     JSON;
    v_patients    JSON;
    v_decisions   JSON;
    v_care_plans  JSON;
    v_doctor_name TEXT;
BEGIN
    IF NOT public.is_manager() THEN
        RETURN json_build_object(
            'success', FALSE,
            'error',   'unauthorized',
            'message', 'Only Health Analytics Managers can run this query.'
        );
    END IF;

    IF NOT EXISTS (SELECT 1 FROM public.doctors WHERE doctor_id = p_doctor_id) THEN
        RETURN json_build_object(
            'success', FALSE,
            'error',   'not_found',
            'message', 'Doctor not found.'
        );
    END IF;

    SELECT (first_name || ' ' || last_name) INTO v_doctor_name
    FROM public.doctors WHERE doctor_id = p_doctor_id;

    -- Section 1: Profile
    SELECT json_build_object(
        'rows', json_build_array(
            json_build_object('field', 'Full Name',        'value', d.first_name || ' ' || d.last_name),
            json_build_object('field', 'Syndicate #',      'value', d.syndicate_number),
            json_build_object('field', 'Specialization',   'value', COALESCE(sdl.specialization, '—')),
            json_build_object('field', 'Phone',            'value', COALESCE(d.phone_number, '—')),
            json_build_object('field', 'Hospital',         'value', COALESCE(h.name, '—')),
            json_build_object('field', 'Status',           'value', d.status),
            json_build_object('field', 'Working Days',     'value', COALESCE(d.working_days, '—')),
            json_build_object('field', 'Working Hours',    'value', COALESCE(d.working_hours_start::text, '—') || ' – ' || COALESCE(d.working_hours_end::text, '—')),
            json_build_object('field', 'Years Experience', 'value', COALESCE(sdl.years_of_experience::text, '—')),
            json_build_object('field', 'Registered',       'value', to_char(d.created_at, 'YYYY-MM-DD'))
        )
    )
    INTO v_profile
    FROM public.doctors d
    LEFT JOIN public.hospitals             h   ON h.hospital_id = d.hospital_id
    LEFT JOIN public.syndicate_doctors_list sdl ON sdl.syndicate_number = d.syndicate_number
    WHERE d.doctor_id = p_doctor_id;

    -- Section 2: Assigned Patients
    SELECT json_build_object(
        'rows', COALESCE(json_agg(row_to_json(t) ORDER BY t.patient_name), '[]'::json)
    )
    INTO v_patients
    FROM (
        SELECT
            (p.first_name || ' ' || p.last_name)      AS patient_name,
            p.national_id                             AS national_id,
            EXTRACT(YEAR FROM AGE(p.birth_date))::int AS age,
            (
                COALESCE(p.has_diabetes::int, 0) +
                COALESCE(p.has_hypertension::int, 0) +
                COALESCE(p.is_smoker::int, 0)
            )                                          AS comorbidities
        FROM public.patients p
        WHERE p.assigned_doctor_id = p_doctor_id
    ) t;

    -- Section 3: Recent Emergency Decisions
    SELECT json_build_object(
        'rows', COALESCE(json_agg(row_to_json(t) ORDER BY t.decision_date DESC), '[]'::json)
    )
    INTO v_decisions
    FROM (
        SELECT
            to_char(ds.completed_at, 'YYYY-MM-DD HH24:MI')      AS decision_date,
            (p.first_name || ' ' || p.last_name)                AS patient,
            COALESCE(md.diagnosis_name, '—')                    AS diagnosis,
            COALESCE(ds.overall_severity::text, '—')            AS severity,
            ds.doctor_decision                                  AS decision
        FROM public.diagnostic_sessions ds
        JOIN public.patients          p  ON p.id = ds.patient_id
        LEFT JOIN public.medical_diagnoses md ON md.diagnosis_id = ds.final_diagnosis_id
        WHERE p.assigned_doctor_id = p_doctor_id
          AND ds.doctor_decision IS NOT NULL
        ORDER BY ds.completed_at DESC
        LIMIT 10
    ) t;

    -- Section 4: Care Plans Created
    SELECT json_build_object(
        'rows', COALESCE(json_agg(row_to_json(t) ORDER BY t.created_date DESC), '[]'::json)
    )
    INTO v_care_plans
    FROM (
        SELECT
            to_char(cp.created_at, 'YYYY-MM-DD')                  AS created_date,
            (p.first_name || ' ' || p.last_name)                  AS patient,
            COALESCE(cp.visit_type, '—')                          AS visit_type,
            cp.status                                              AS status,
            CASE WHEN cp.is_acknowledged THEN 'Yes' ELSE 'No' END  AS acknowledged
        FROM public.care_plans cp
        JOIN public.patients p ON p.id = cp.patient_id
        WHERE cp.doctor_id = p_doctor_id
        ORDER BY cp.created_at DESC
        LIMIT 10
    ) t;

    RETURN json_build_object(
        'success',      TRUE,
        'query_code',   'drilldown_doctor',
        'query_title',  'Doctor Profile — Dr. ' || v_doctor_name,
        'generated_at', now(),
        'parameters',   json_build_object('doctor_id', p_doctor_id),
        'is_drilldown', TRUE,
        'sections',     json_build_array(
            json_build_object(
                'title',   'Profile',
                'columns', json_build_array(
                    json_build_object('key', 'field', 'label', 'Field'),
                    json_build_object('key', 'value', 'label', 'Value')
                ),
                'rows',    v_profile->'rows'
            ),
            json_build_object(
                'title',   'Assigned Patients',
                'columns', json_build_array(
                    json_build_object('key', 'patient_name',  'label', 'Patient Name'),
                    json_build_object('key', 'national_id',   'label', 'National ID'),
                    json_build_object('key', 'age',           'label', 'Age'),
                    json_build_object('key', 'comorbidities', 'label', 'Risk Factors')
                ),
                'rows',    v_patients->'rows'
            ),
            json_build_object(
                'title',   'Recent Emergency Decisions',
                'columns', json_build_array(
                    json_build_object('key', 'decision_date', 'label', 'Date'),
                    json_build_object('key', 'patient',       'label', 'Patient'),
                    json_build_object('key', 'diagnosis',     'label', 'Diagnosis'),
                    json_build_object('key', 'severity',      'label', 'Severity'),
                    json_build_object('key', 'decision',      'label', 'Decision')
                ),
                'rows',    v_decisions->'rows'
            ),
            json_build_object(
                'title',   'Care Plans Created (Last 10)',
                'columns', json_build_array(
                    json_build_object('key', 'created_date', 'label', 'Date'),
                    json_build_object('key', 'patient',      'label', 'Patient'),
                    json_build_object('key', 'visit_type',   'label', 'Visit Type'),
                    json_build_object('key', 'status',       'label', 'Status'),
                    json_build_object('key', 'acknowledged', 'label', 'Acknowledged')
                ),
                'rows',    v_care_plans->'rows'
            )
        )
    );
END;
$function$;