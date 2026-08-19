-- =============================================================================
-- Function: public.q_comorbidity_patients
-- =============================================================================

CREATE OR REPLACE FUNCTION public.q_comorbidity_patients()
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

    SELECT
        json_agg(row_to_json(t) ORDER BY t.comorbidity_count DESC, t.patient_name),
        COUNT(*)
    INTO v_rows, v_count
    FROM (
        SELECT
            (p.first_name || ' ' || p.last_name)                AS patient_name,
            p.national_id                                       AS national_id,
            EXTRACT(YEAR FROM AGE(p.birth_date))::int           AS age,
            COALESCE(h.name, '—')                               AS hospital,
            COALESCE((d.first_name || ' ' || d.last_name), '—') AS doctor,
            CASE WHEN p.has_diabetes     THEN 'Yes' ELSE 'No' END AS diabetes,
            CASE WHEN p.has_hypertension THEN 'Yes' ELSE 'No' END AS hypertension,
            CASE WHEN p.is_smoker        THEN 'Yes' ELSE 'No' END AS smoker,
            (
                COALESCE(p.has_diabetes::int, 0) +
                COALESCE(p.has_hypertension::int, 0) +
                COALESCE(p.is_smoker::int, 0)
            )                                                    AS comorbidity_count
        FROM public.patients      p
        LEFT JOIN public.hospitals h ON h.hospital_id = p.assigned_hospital_id
        LEFT JOIN public.doctors   d ON d.doctor_id   = p.assigned_doctor_id
        WHERE (
            COALESCE(p.has_diabetes::int, 0) +
            COALESCE(p.has_hypertension::int, 0) +
            COALESCE(p.is_smoker::int, 0)
        ) >= 2
    ) t;

    RETURN json_build_object(
        'success',      TRUE,
        'query_code',   'comorbidity_cohort',
        'query_title',  'Patients with Multiple Co-morbidities',
        'generated_at', now(),
        'parameters',   json_build_object('min_comorbidities', 2),
        'columns',      json_build_array(
            json_build_object('key', 'patient_name',      'label', 'Patient Name'),
            json_build_object('key', 'national_id',       'label', 'National ID'),
            json_build_object('key', 'age',               'label', 'Age'),
            json_build_object('key', 'hospital',          'label', 'Hospital'),
            json_build_object('key', 'doctor',            'label', 'Doctor'),
            json_build_object('key', 'diabetes',          'label', 'Diabetes'),
            json_build_object('key', 'hypertension',      'label', 'Hypertension'),
            json_build_object('key', 'smoker',            'label', 'Smoker'),
            json_build_object('key', 'comorbidity_count', 'label', 'Risk Factors')
        ),
        'rows',         COALESCE(v_rows, '[]'::json),
        'totals',       json_build_object(
            'patient_name',      'Total Patients',
            'national_id',       NULL,
            'age',               NULL,
            'hospital',          NULL,
            'doctor',            NULL,
            'diabetes',          NULL,
            'hypertension',      NULL,
            'smoker',            NULL,
            'comorbidity_count', v_count
        )
    );
END;
$function$;