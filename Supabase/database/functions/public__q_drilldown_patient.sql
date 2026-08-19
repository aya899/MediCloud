-- =============================================================================
-- Function: public.q_drilldown_patient
-- =============================================================================

CREATE OR REPLACE FUNCTION public.q_drilldown_patient(p_patient_id uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_demographics    JSON;
    v_medical_history JSON;
    v_recent_vitals   JSON;
    v_sessions        JSON;
    v_emergencies     JSON;
    v_care_plans      JSON;
    v_insurance       JSON;
    v_patient_name    TEXT;
BEGIN
    IF NOT public.is_manager() THEN
        RETURN json_build_object(
            'success', FALSE,
            'error',   'unauthorized',
            'message', 'Only Health Analytics Managers can run this query.'
        );
    END IF;

    IF NOT EXISTS (SELECT 1 FROM public.patients WHERE id = p_patient_id) THEN
        RETURN json_build_object(
            'success', FALSE,
            'error',   'not_found',
            'message', 'Patient not found.'
        );
    END IF;

    -- Get patient name for the title
    SELECT (first_name || ' ' || last_name) INTO v_patient_name
    FROM public.patients WHERE id = p_patient_id;

    -- Section 1: Demographics
    SELECT json_build_object(
        'rows', json_build_array(
            json_build_object('field', 'Full Name',     'value', p.first_name || ' ' || p.last_name),
            json_build_object('field', 'National ID',   'value', p.national_id),
            json_build_object('field', 'Age',           'value', EXTRACT(YEAR FROM AGE(p.birth_date))::int),
            json_build_object('field', 'Gender',        'value', COALESCE(p.gender::text, '—')),
            json_build_object('field', 'Blood Type',    'value', COALESCE(p.blood_type::text, '—')),
            json_build_object('field', 'Phone',         'value', COALESCE(p.phone_number, '—')),
            json_build_object('field', 'Address',       'value', COALESCE(p.home_address, '—')),
            json_build_object('field', 'Hospital',      'value', COALESCE(h.name, 'Not Assigned')),
            json_build_object('field', 'Doctor',        'value', COALESCE((d.first_name || ' ' || d.last_name), 'Not Assigned')),
            json_build_object('field', 'Registered',    'value', to_char(p.created_at, 'YYYY-MM-DD'))
        )
    )
    INTO v_demographics
    FROM public.patients p
    LEFT JOIN public.hospitals h ON h.hospital_id = p.assigned_hospital_id
    LEFT JOIN public.doctors   d ON d.doctor_id   = p.assigned_doctor_id
    WHERE p.id = p_patient_id;

    -- Section 2: Medical History
    SELECT json_build_object(
        'rows', json_build_array(
            json_build_object('field', 'Diabetes',         'value', CASE WHEN p.has_diabetes     THEN 'Yes' ELSE 'No' END),
            json_build_object('field', 'Hypertension',     'value', CASE WHEN p.has_hypertension THEN 'Yes' ELSE 'No' END),
            json_build_object('field', 'Smoker',           'value', CASE WHEN p.is_smoker        THEN 'Yes' ELSE 'No' END),
            json_build_object('field', 'Resting BP (Sys)', 'value', COALESCE(p.resting_bp_systolic::text, '—')),
            json_build_object('field', 'Cholesterol',      'value', COALESCE(p.cholesterol_level::text, '—')),
            json_build_object('field', 'Height (cm)',      'value', COALESCE(p.height::text, '—')),
            json_build_object('field', 'Weight (kg)',      'value', COALESCE(p.weight::text, '—'))
        )
    )
    INTO v_medical_history
    FROM public.patients p WHERE p.id = p_patient_id;

    -- Section 3: Recent Vital Signs (last 10)
    SELECT json_build_object(
        'rows', COALESCE(json_agg(row_to_json(t) ORDER BY t.recorded_at DESC), '[]'::json)
    )
    INTO v_recent_vitals
    FROM (
        SELECT
            to_char(r.created_at, 'YYYY-MM-DD HH24:MI') AS recorded_at,
            r.heart_rate                                AS heart_rate,
            r.blood_oxygen                              AS blood_oxygen,
            r.reading_status::text                      AS status
        FROM public.heart_health_readings r
        WHERE r.patient_id = p_patient_id
        ORDER BY r.created_at DESC
        LIMIT 10
    ) t;

    -- Section 4: Diagnostic Sessions
    SELECT json_build_object(
        'rows', COALESCE(json_agg(row_to_json(t) ORDER BY t.session_date DESC), '[]'::json)
    )
    INTO v_sessions
    FROM (
        SELECT
            to_char(ds.started_at, 'YYYY-MM-DD HH24:MI')         AS session_date,
            ds.status::text                                       AS status,
            COALESCE(md.diagnosis_name, '—')                      AS diagnosis,
            COALESCE(ds.overall_severity::text, '—')              AS severity,
            COALESCE(ROUND((ds.probability_score * 100)::numeric, 1)::text || '%', '—') AS probability,
            COALESCE(ds.doctor_decision, '—')                     AS doctor_decision
        FROM public.diagnostic_sessions ds
        LEFT JOIN public.medical_diagnoses md ON md.diagnosis_id = ds.final_diagnosis_id
        WHERE ds.patient_id = p_patient_id
        ORDER BY ds.started_at DESC
        LIMIT 10
    ) t;

    -- Section 5: Emergency Alerts
    SELECT json_build_object(
        'rows', COALESCE(json_agg(row_to_json(t) ORDER BY t.alert_date DESC), '[]'::json)
    )
    INTO v_emergencies
    FROM (
        SELECT
            to_char(ea.created_at, 'YYYY-MM-DD HH24:MI') AS alert_date,
            ea.severity                                  AS severity,
            ea.alert_type                                AS alert_type,
            CASE WHEN ea.is_acknowledged THEN 'Yes' ELSE 'No' END AS acknowledged,
            COALESCE(ea.acknowledged_by, '—')            AS acknowledged_by
        FROM public.emergency_alerts ea
        WHERE ea.patient_id = p_patient_id
        ORDER BY ea.created_at DESC
        LIMIT 10
    ) t;

    -- Section 6: Care Plans
    SELECT json_build_object(
        'rows', COALESCE(json_agg(row_to_json(t) ORDER BY t.created_date DESC), '[]'::json)
    )
    INTO v_care_plans
    FROM (
        SELECT
            to_char(cp.created_at, 'YYYY-MM-DD')                  AS created_date,
            COALESCE((d.first_name || ' ' || d.last_name), '—')   AS doctor,
            COALESCE(cp.visit_type, '—')                          AS visit_type,
            cp.status                                              AS status,
            CASE WHEN cp.is_acknowledged THEN 'Yes' ELSE 'No' END  AS acknowledged
        FROM public.care_plans cp
        LEFT JOIN public.doctors d ON d.doctor_id = cp.doctor_id
        WHERE cp.patient_id = p_patient_id
        ORDER BY cp.created_at DESC
        LIMIT 10
    ) t;

    -- Section 7: Insurance Coverage
    SELECT json_build_object(
        'rows', COALESCE(json_agg(row_to_json(t)), '[]'::json)
    )
    INTO v_insurance
    FROM (
        SELECT
            COALESCE(ip.name, '—')                          AS provider,
            pic.insurance_number                            AS insurance_number,
            COALESCE(pic.plan_type, '—')                    AS plan_type,
            to_char(pic.coverage_start_date, 'YYYY-MM-DD')  AS start_date,
            COALESCE(to_char(pic.coverage_end_date, 'YYYY-MM-DD'), 'Open') AS end_date,
            CASE WHEN pic.is_verified THEN 'Yes' ELSE 'No' END AS verified
        FROM public.patient_insurance_coverage pic
        LEFT JOIN public.insurance_providers ip ON ip.id = pic.provider_id
        WHERE pic.patient_id = p_patient_id
    ) t;

    RETURN json_build_object(
        'success',      TRUE,
        'query_code',   'drilldown_patient',
        'query_title',  'Patient Profile — ' || v_patient_name,
        'generated_at', now(),
        'parameters',   json_build_object('patient_id', p_patient_id),
        'is_drilldown', TRUE,
        'sections',     json_build_array(
            json_build_object(
                'title',   'Demographics',
                'columns', json_build_array(
                    json_build_object('key', 'field', 'label', 'Field'),
                    json_build_object('key', 'value', 'label', 'Value')
                ),
                'rows',    v_demographics->'rows'
            ),
            json_build_object(
                'title',   'Medical History',
                'columns', json_build_array(
                    json_build_object('key', 'field', 'label', 'Risk Factor'),
                    json_build_object('key', 'value', 'label', 'Status')
                ),
                'rows',    v_medical_history->'rows'
            ),
            json_build_object(
                'title',   'Recent Vital Signs (Last 10)',
                'columns', json_build_array(
                    json_build_object('key', 'recorded_at',  'label', 'Recorded At'),
                    json_build_object('key', 'heart_rate',   'label', 'Heart Rate'),
                    json_build_object('key', 'blood_oxygen', 'label', 'SpO₂'),
                    json_build_object('key', 'status',       'label', 'Status')
                ),
                'rows',    v_recent_vitals->'rows'
            ),
            json_build_object(
                'title',   'Diagnostic Sessions (Last 10)',
                'columns', json_build_array(
                    json_build_object('key', 'session_date',     'label', 'Date'),
                    json_build_object('key', 'status',           'label', 'Status'),
                    json_build_object('key', 'diagnosis',        'label', 'Diagnosis'),
                    json_build_object('key', 'severity',         'label', 'Severity'),
                    json_build_object('key', 'probability',      'label', 'Probability'),
                    json_build_object('key', 'doctor_decision',  'label', 'Decision')
                ),
                'rows',    v_sessions->'rows'
            ),
            json_build_object(
                'title',   'Emergency Alerts (Last 10)',
                'columns', json_build_array(
                    json_build_object('key', 'alert_date',      'label', 'Date'),
                    json_build_object('key', 'severity',        'label', 'Severity'),
                    json_build_object('key', 'alert_type',      'label', 'Type'),
                    json_build_object('key', 'acknowledged',    'label', 'Ack'),
                    json_build_object('key', 'acknowledged_by', 'label', 'Ack By')
                ),
                'rows',    v_emergencies->'rows'
            ),
            json_build_object(
                'title',   'Care Plans (Last 10)',
                'columns', json_build_array(
                    json_build_object('key', 'created_date',  'label', 'Date'),
                    json_build_object('key', 'doctor',        'label', 'Doctor'),
                    json_build_object('key', 'visit_type',    'label', 'Visit Type'),
                    json_build_object('key', 'status',        'label', 'Status'),
                    json_build_object('key', 'acknowledged',  'label', 'Acknowledged')
                ),
                'rows',    v_care_plans->'rows'
            ),
            json_build_object(
                'title',   'Insurance Coverage',
                'columns', json_build_array(
                    json_build_object('key', 'provider',         'label', 'Provider'),
                    json_build_object('key', 'insurance_number', 'label', 'Insurance #'),
                    json_build_object('key', 'plan_type',        'label', 'Plan'),
                    json_build_object('key', 'start_date',       'label', 'Start'),
                    json_build_object('key', 'end_date',         'label', 'End'),
                    json_build_object('key', 'verified',         'label', 'Verified')
                ),
                'rows',    v_insurance->'rows'
            )
        )
    );
END;
$function$;