-- =============================================================================
-- Function: public.q_acs_patients
-- =============================================================================

CREATE OR REPLACE FUNCTION public.q_acs_patients(p_from date DEFAULT ((CURRENT_DATE - '30 days'::interval))::date, p_to date DEFAULT CURRENT_DATE)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_rows  JSON;
    v_count INT;
BEGIN
    IF NOT public.is_manager() THEN
        RETURN json_build_object(
            'success', FALSE,
            'error',   'unauthorized',
            'message', 'Only Health Analytics Managers can run this query.'
        );
    END IF;

    IF p_from > p_to THEN
        RETURN json_build_object(
            'success', FALSE,
            'error',   'invalid_range',
            'message', 'Start date must be before end date.'
        );
    END IF;

    SELECT
        json_agg(row_to_json(t) ORDER BY t.diagnosis_date DESC),
        COUNT(*)
    INTO v_rows, v_count
    FROM (
        SELECT
            (p.first_name || ' ' || p.last_name)                AS patient_name,
            p.national_id                                       AS national_id,
            EXTRACT(YEAR FROM AGE(p.birth_date))::int           AS age,
            p.gender::text                                      AS gender,
            COALESCE(h.name, '—')                               AS hospital,
            COALESCE((d.first_name || ' ' || d.last_name), '—') AS doctor,
            md.severity::text                                   AS severity,
            to_char(ds.completed_at, 'YYYY-MM-DD')              AS diagnosis_date
        FROM public.diagnostic_sessions ds
        JOIN public.patients          p  ON p.id = ds.patient_id
        JOIN public.medical_diagnoses md ON md.diagnosis_id = ds.final_diagnosis_id
        LEFT JOIN public.hospitals    h  ON h.hospital_id = p.assigned_hospital_id
        LEFT JOIN public.doctors      d  ON d.doctor_id   = p.assigned_doctor_id
        WHERE ds.status = 'completed'
          AND md.diagnosis_name ILIKE '%ACS%'
          AND ds.completed_at >= p_from
          AND ds.completed_at <  (p_to + INTERVAL '1 day')
    ) t;

    RETURN json_build_object(
        'success',      TRUE,
        'query_code',   'acs_cohort',
        'query_title',  'ACS Cohort — Recent Diagnoses',
        'generated_at', now(),
        'parameters',   json_build_object('from', p_from, 'to', p_to),
        'columns',      json_build_array(
            json_build_object('key', 'patient_name',   'label', 'Patient Name'),
            json_build_object('key', 'national_id',    'label', 'National ID'),
            json_build_object('key', 'age',            'label', 'Age'),
            json_build_object('key', 'gender',         'label', 'Gender'),
            json_build_object('key', 'hospital',       'label', 'Hospital'),
            json_build_object('key', 'doctor',         'label', 'Doctor'),
            json_build_object('key', 'severity',       'label', 'Severity'),
            json_build_object('key', 'diagnosis_date', 'label', 'Diagnosis Date')
        ),
        'rows',         COALESCE(v_rows, '[]'::json),
        'totals',       json_build_object(
            'patient_name',   'Total Patients',
            'national_id',    NULL,
            'age',            NULL,
            'gender',         NULL,
            'hospital',       NULL,
            'doctor',         NULL,
            'severity',       NULL,
            'diagnosis_date', v_count
        )
    );
END;
$function$;