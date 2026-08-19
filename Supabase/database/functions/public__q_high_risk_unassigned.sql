-- =============================================================================
-- Function: public.q_high_risk_unassigned
-- =============================================================================

CREATE OR REPLACE FUNCTION public.q_high_risk_unassigned()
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
        json_agg(row_to_json(t) ORDER BY t.risk_score DESC, t.patient_name),
        COUNT(*)
    INTO v_rows, v_count
    FROM (
        SELECT
            (p.first_name || ' ' || p.last_name)         AS patient_name,
            p.national_id                                AS national_id,
            EXTRACT(YEAR FROM AGE(p.birth_date))::int    AS age,
            COALESCE(h.name, '—')                        AS hospital,
            COALESCE(p.phone_number, '—')                AS phone,
            (
                COALESCE(p.has_diabetes::int, 0) +
                COALESCE(p.has_hypertension::int, 0) +
                COALESCE(p.is_smoker::int, 0)
            )                                             AS comorbidity_count,
            (
                SELECT COUNT(*)
                FROM public.emergency_alerts ea
                WHERE ea.patient_id = p.id
                  AND ea.created_at >= (now() - INTERVAL '30 days')
            )                                             AS recent_alerts,
            -- Composite risk score (used for ranking)
            (
                COALESCE(p.has_diabetes::int, 0) +
                COALESCE(p.has_hypertension::int, 0) +
                COALESCE(p.is_smoker::int, 0) +
                LEAST(
                    (SELECT COUNT(*) FROM public.emergency_alerts ea
                     WHERE ea.patient_id = p.id
                       AND ea.created_at >= (now() - INTERVAL '30 days')),
                    5
                )
            )                                             AS risk_score
        FROM public.patients      p
        LEFT JOIN public.hospitals h ON h.hospital_id = p.assigned_hospital_id
        WHERE p.assigned_doctor_id IS NULL
          AND (
                COALESCE(p.has_diabetes, FALSE)
             OR COALESCE(p.has_hypertension, FALSE)
             OR COALESCE(p.is_smoker, FALSE)
             OR EXISTS (
                    SELECT 1 FROM public.emergency_alerts ea
                    WHERE ea.patient_id = p.id
                      AND ea.created_at >= (now() - INTERVAL '30 days')
                )
          )
    ) t;

    RETURN json_build_object(
        'success',      TRUE,
        'query_code',   'high_risk_unassigned',
        'query_title',  'High-Risk Patients Without Assigned Doctor',
        'generated_at', now(),
        'parameters',   json_build_object(),
        'columns',      json_build_array(
            json_build_object('key', 'patient_name',      'label', 'Patient Name'),
            json_build_object('key', 'national_id',       'label', 'National ID'),
            json_build_object('key', 'age',               'label', 'Age'),
            json_build_object('key', 'hospital',          'label', 'Hospital'),
            json_build_object('key', 'phone',             'label', 'Phone'),
            json_build_object('key', 'comorbidity_count', 'label', 'Co-morbidities'),
            json_build_object('key', 'recent_alerts',     'label', 'Alerts (30d)'),
            json_build_object('key', 'risk_score',        'label', 'Risk Score')
        ),
        'rows',         COALESCE(v_rows, '[]'::json),
        'totals',       json_build_object(
            'patient_name',      'Total Patients',
            'national_id',       NULL,
            'age',               NULL,
            'hospital',          NULL,
            'phone',             NULL,
            'comorbidity_count', NULL,
            'recent_alerts',     NULL,
            'risk_score',        v_count
        )
    );
END;
$function$;