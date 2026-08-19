-- =============================================================================
-- Function: public.q_ai_accuracy_doctor_agreement
-- =============================================================================

CREATE OR REPLACE FUNCTION public.q_ai_accuracy_doctor_agreement()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_total      INT;
    v_agree      INT;
    v_disagree   INT;
    v_rows       JSON;
    v_rate       NUMERIC;
BEGIN
    IF NOT public.is_manager() THEN
        RETURN json_build_object(
            'success', FALSE,
            'error',   'unauthorized',
            'message', 'Only Health Analytics Managers can run this query.'
        );
    END IF;

    -- Count agreements vs disagreements
    -- Agreement logic:
    --   - AI severity in (high, critical) AND doctor said ER         → AGREE
    --   - AI severity in (low, medium)    AND doctor said No ER      → AGREE
    -- 'doctor_decision' is normalized: contains "no" → No ER, else → ER
    SELECT
        COUNT(*),
        COUNT(*) FILTER (
            WHERE (md.severity::text IN ('high', 'critical')
                   AND LOWER(ds.doctor_decision) NOT LIKE '%no%')
               OR (md.severity::text IN ('low', 'medium')
                   AND LOWER(ds.doctor_decision) LIKE '%no%')
        ),
        COUNT(*) FILTER (
            WHERE NOT (
                (md.severity::text IN ('high', 'critical')
                 AND LOWER(ds.doctor_decision) NOT LIKE '%no%')
             OR (md.severity::text IN ('low', 'medium')
                 AND LOWER(ds.doctor_decision) LIKE '%no%')
            )
        )
    INTO v_total, v_agree, v_disagree
    FROM public.diagnostic_sessions ds
    JOIN public.medical_diagnoses md
      ON md.diagnosis_id = ds.final_diagnosis_id
    WHERE ds.status = 'completed'
      AND ds.doctor_decision IS NOT NULL
      AND ds.final_diagnosis_id IS NOT NULL;

    v_rate := CASE WHEN v_total = 0 THEN 0
                   ELSE ROUND((v_agree::numeric / v_total) * 100, 1)
              END;

    -- Per-severity breakdown
    SELECT json_agg(row_to_json(t) ORDER BY t.severity)
    INTO v_rows
    FROM (
        SELECT
            md.severity::text                                         AS severity,
            COUNT(*)                                                  AS total_sessions,
            COUNT(*) FILTER (WHERE LOWER(ds.doctor_decision) NOT LIKE '%no%') AS sent_to_er,
            COUNT(*) FILTER (WHERE LOWER(ds.doctor_decision) LIKE '%no%')     AS no_er,
            CASE WHEN COUNT(*) = 0 THEN 0
                 ELSE ROUND(
                    (COUNT(*) FILTER (
                        WHERE (md.severity::text IN ('high', 'critical')
                               AND LOWER(ds.doctor_decision) NOT LIKE '%no%')
                           OR (md.severity::text IN ('low', 'medium')
                               AND LOWER(ds.doctor_decision) LIKE '%no%')
                    )::numeric / COUNT(*)) * 100, 1
                 )
            END                                                        AS agreement_rate
        FROM public.diagnostic_sessions ds
        JOIN public.medical_diagnoses md
          ON md.diagnosis_id = ds.final_diagnosis_id
        WHERE ds.status = 'completed'
          AND ds.doctor_decision IS NOT NULL
        GROUP BY md.severity
    ) t;

    RETURN json_build_object(
        'success',      TRUE,
        'query_code',   'ai_accuracy_doctor_agreement',
        'query_title',  'AI Accuracy — Doctor Agreement Rate',
        'generated_at', now(),
        'parameters',   json_build_object(),
        'columns',      json_build_array(
            json_build_object('key', 'severity',        'label', 'AI Severity'),
            json_build_object('key', 'total_sessions',  'label', 'Total Sessions'),
            json_build_object('key', 'sent_to_er',      'label', 'Sent to ER'),
            json_build_object('key', 'no_er',           'label', 'No ER Needed'),
            json_build_object('key', 'agreement_rate',  'label', 'Agreement (%)')
        ),
        'rows',         COALESCE(v_rows, '[]'::json),
        'totals',       json_build_object(
            'severity',       'Overall',
            'total_sessions', v_total,
            'sent_to_er',     NULL,
            'no_er',          NULL,
            'agreement_rate', v_rate
        )
    );
END;
$function$;