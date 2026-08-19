-- =============================================================================
-- Function: public.q_ai_diagnosis_distribution
-- =============================================================================

CREATE OR REPLACE FUNCTION public.q_ai_diagnosis_distribution()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_rows  JSON;
    v_total INT;
BEGIN
    IF NOT public.is_manager() THEN
        RETURN json_build_object(
            'success', FALSE,
            'error',   'unauthorized',
            'message', 'Only Health Analytics Managers can run this query.'
        );
    END IF;

    -- Total completed sessions with a final diagnosis
    SELECT COUNT(*) INTO v_total
    FROM public.diagnostic_sessions
    WHERE status = 'completed'
      AND final_diagnosis_id IS NOT NULL;

    SELECT json_agg(row_to_json(t))
    INTO v_rows
    FROM (
        SELECT
            md.diagnosis_name        AS diagnosis,
            md.severity::text        AS severity,
            COUNT(ds.session_id)     AS count,
            CASE WHEN v_total = 0 THEN 0
                 ELSE ROUND((COUNT(ds.session_id)::numeric / v_total) * 100, 1)
            END                      AS percentage
        FROM public.medical_diagnoses md
        LEFT JOIN public.diagnostic_sessions ds
               ON ds.final_diagnosis_id = md.diagnosis_id
              AND ds.status = 'completed'
        GROUP BY md.diagnosis_id, md.diagnosis_name, md.severity
        ORDER BY count DESC
    ) t;

    RETURN json_build_object(
        'success',      TRUE,
        'query_code',   'ai_diagnosis_distribution',
        'query_title',  'AI Diagnosis Distribution Across All Patients',
        'generated_at', now(),
        'parameters',   json_build_object(),
        'columns',      json_build_array(
            json_build_object('key', 'diagnosis',  'label', 'Diagnosis'),
            json_build_object('key', 'severity',   'label', 'Severity'),
            json_build_object('key', 'count',      'label', 'Sessions'),
            json_build_object('key', 'percentage', 'label', 'Percentage (%)')
        ),
        'rows',         COALESCE(v_rows, '[]'::json),
        'totals',       json_build_object(
            'diagnosis',  'Total',
            'severity',   '—',
            'count',      v_total,
            'percentage', 100.0
        )
    );
END;
$function$;