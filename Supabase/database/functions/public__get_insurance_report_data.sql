-- =============================================================================
-- Function: public.get_insurance_report_data
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_insurance_report_data()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    result JSONB;
    q_start TIMESTAMP := date_trunc('quarter', now());
    q_end   TIMESTAMP := now();
    m1_start TIMESTAMP := q_start;
    m1_end   TIMESTAMP := q_start + interval '1 month' - interval '1 second';
    m2_start TIMESTAMP := q_start + interval '1 month';
    m2_end   TIMESTAMP := q_start + interval '2 months' - interval '1 second';
    m3_start TIMESTAMP := q_start + interval '2 months';
    m3_end   TIMESTAMP := q_start + interval '3 months' - interval '1 second';
BEGIN
    -- Aggregated result construction
    SELECT jsonb_build_object(
        'metadata', jsonb_build_object(
            'quarter', 'Q' || extract(quarter from q_start),
            'year', extract(year from q_start),
            'generated_at', now()
        ),
        'page_1', jsonb_build_object(
            'start_q', (
                SELECT jsonb_build_object(
                    'total_patients', count(DISTINCT p.id),
                    'severity_counts', jsonb_build_object(
                        'low', count(*) FILTER (WHERE r.severity = 'low'),
                        'medium', count(*) FILTER (WHERE r.severity = 'medium'),
                        'high', count(*) FILTER (WHERE r.severity = 'high'),
                        'critical', count(*) FILTER (WHERE r.severity = 'critical')
                    )
                )
                FROM patients p
                JOIN patient_insurance_coverage pic ON p.id = pic.patient_id
                LEFT JOIN LATERAL (
                    -- Get the latest diagnosis severity for the patient at the start of the quarter
                    SELECT md.severity 
                    FROM diagnostic_sessions ds
                    JOIN medical_diagnoses md ON ds.final_diagnosis_id = md.diagnosis_id
                    WHERE ds.patient_id = p.id AND ds.started_at <= m1_end
                    ORDER BY ds.started_at DESC LIMIT 1
                ) r ON true
                WHERE pic.is_active = true
            ),
            'end_q', (
                SELECT jsonb_build_object(
                    'total_patients', count(DISTINCT p.id),
                    'severity_counts', jsonb_build_object(
                        'low', count(*) FILTER (WHERE r.severity = 'low'),
                        'medium', count(*) FILTER (WHERE r.severity = 'medium'),
                        'high', count(*) FILTER (WHERE r.severity = 'high'),
                        'critical', count(*) FILTER (WHERE r.severity = 'critical')
                    )
                )
                FROM patients p
                JOIN patient_insurance_coverage pic ON p.id = pic.patient_id
                LEFT JOIN LATERAL (
                    -- Get the latest diagnosis severity for the patient at the end of the quarter
                    SELECT md.severity 
                    FROM diagnostic_sessions ds
                    JOIN medical_diagnoses md ON ds.final_diagnosis_id = md.diagnosis_id
                    WHERE ds.patient_id = p.id AND ds.started_at <= q_end
                    ORDER BY ds.started_at DESC LIMIT 1
                ) r ON true
                WHERE pic.is_active = true
            )
        ),
        'page_2', (
            SELECT jsonb_agg(d_row) FROM (
                SELECT 
                    md.diagnosis_name as diagnosis,
                    md.severity,
                    count(DISTINCT ds.patient_id) as patient_count,
                    round((count(DISTINCT ds.patient_id)::numeric / NULLIF((SELECT count(*) FROM patient_insurance_coverage WHERE is_active = true), 0) * 100), 1) as pct,
                    round(avg(extract(year from age(p.birth_date)))::numeric, 1) as avg_age
                FROM diagnostic_sessions ds
                JOIN medical_diagnoses md ON ds.final_diagnosis_id = md.diagnosis_id
                JOIN patients p ON ds.patient_id = p.id
                JOIN patient_insurance_coverage pic ON p.id = pic.patient_id
                WHERE pic.is_active = true AND ds.started_at BETWEEN q_start AND q_end
                GROUP BY md.diagnosis_name, md.severity
                ORDER BY patient_count DESC
            ) d_row
        ),
        'page_3', jsonb_build_object(
            'monthly_metrics', (
                SELECT jsonb_agg(m_row) FROM (
                    SELECT 
                        to_char(m_start, 'Month') as month_name,
                        count(ea.alert_id) as total_emergencies,
                        count(ea.alert_id) FILTER (WHERE ea.acknowledged_by = 'hospital') as admissions,
                        0 as fatalities,
                        round(avg(EXTRACT(EPOCH FROM (ea.acknowledged_at - ea.created_at))/60)::numeric, 1) as avg_response_time
                    FROM (
                        SELECT m1_start as m_start, m1_end as m_end UNION ALL
                        SELECT m2_start, m2_end UNION ALL
                        SELECT m3_start, m3_end
                    ) months
                    LEFT JOIN (
                        SELECT ea.* FROM emergency_alerts ea
                        JOIN patient_insurance_coverage pic ON ea.patient_id = pic.patient_id
                        WHERE pic.is_active = true
                    ) ea ON ea.created_at BETWEEN months.m_start AND months.m_end
                    GROUP BY m_start, m_end
                    ORDER BY m_start
                ) m_row
            )
        )
    ) INTO result;

    RETURN result;
END;
$function$;