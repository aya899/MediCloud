-- =============================================================================
-- Function: public.get_complete_master_dashboard
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_complete_master_dashboard()
 RETURNS json
 LANGUAGE sql
 STABLE
AS $function$
WITH patient_age_distribution AS (
    SELECT 
        age_range AS age_group,
        COUNT(*) FILTER (WHERE LOWER(gender::text) IN ('male', 'm')) AS male,
        COUNT(*) FILTER (WHERE LOWER(gender::text) IN ('female', 'f')) AS female,
        COUNT(*) AS total,
        ROUND((COUNT(*)::float / NULLIF((SELECT COUNT(*) FROM public.patients), 0) * 100)::numeric, 1) AS percentage
    FROM (
        SELECT 
            gender::text AS gender,
            CASE 
                WHEN EXTRACT(YEAR FROM AGE(birth_date)) BETWEEN 18 AND 30 THEN '18-30'
                WHEN EXTRACT(YEAR FROM AGE(birth_date)) BETWEEN 31 AND 40 THEN '31-40'
                WHEN EXTRACT(YEAR FROM AGE(birth_date)) BETWEEN 41 AND 50 THEN '41-50'
                WHEN EXTRACT(YEAR FROM AGE(birth_date)) BETWEEN 51 AND 60 THEN '51-60'
                WHEN EXTRACT(YEAR FROM AGE(birth_date)) BETWEEN 61 AND 70 THEN '61-70'
                ELSE '71+'
            END AS age_range
        FROM public.patients
        WHERE birth_date IS NOT NULL
    ) subquery
    GROUP BY age_range
    ORDER BY age_range
),
gender_distribution AS (
    SELECT 
        CASE 
            WHEN LOWER(gender::text) IN ('male', 'm') THEN 'Male'
            WHEN LOWER(gender::text) IN ('female', 'f') THEN 'Female'
            ELSE 'Other'
        END AS gender_text,
        COUNT(*) AS gender_count
    FROM public.patients
    WHERE gender IS NOT NULL
    GROUP BY LOWER(gender::text)
),
gender_totals AS (
    SELECT SUM(gender_count) AS final_total FROM gender_distribution
),
severity_stats AS (
    SELECT 
        period_label,
        overall_severity,
        COUNT(*) as status_count,
        SUM(COUNT(*)) OVER(PARTITION BY period_label) as total_in_period
    FROM (
        SELECT 
            CASE 
                WHEN started_at < NOW() - INTERVAL '3 months' THEN 'Start of Quarter'
                ELSE 'End of Quarter'
            END as period_label,
            COALESCE(overall_severity::text, 'low') as overall_severity
        FROM public.diagnostic_sessions
    ) t
    GROUP BY period_label, overall_severity
),
diagnosis_stats AS (
    SELECT 
        md.diagnosis_name as diagnosis,
        md.severity::text as severity,
        COUNT(DISTINCT ds.patient_id) as patients,
        ROUND(
            COUNT(DISTINCT ds.patient_id) * 100.0 / 
            NULLIF((SELECT COUNT(DISTINCT patient_id) FROM diagnostic_sessions WHERE final_diagnosis_id IS NOT NULL), 0),
            1
        ) as percentage,
        ROUND(
            AVG(EXTRACT(YEAR FROM AGE(p.birth_date)))::numeric, 
            1
        ) as avgAge,
        CASE 
            WHEN md.severity::text = 'low' THEN '#4CAF50'
            WHEN md.severity::text = 'medium' THEN '#FFA726'
            WHEN md.severity::text = 'high' THEN '#FF7043'
            WHEN md.severity::text = 'critical' THEN '#D32F2F'
            ELSE '#757575'
        END as color
    FROM diagnostic_sessions ds
    JOIN medical_diagnoses md ON ds.final_diagnosis_id = md.diagnosis_id
    JOIN patients p ON ds.patient_id = p.id
    WHERE ds.final_diagnosis_id IS NOT NULL
        AND ds.completed_at IS NOT NULL
    GROUP BY md.diagnosis_id, md.diagnosis_name, md.severity
),
overall_stats AS (
    SELECT 
        COUNT(DISTINCT p.id) as total_patients,
        COUNT(DISTINCT CASE WHEN md.severity::text = 'critical' THEN ds.patient_id END) as critical_cases,
        COUNT(DISTINCT CASE WHEN md.severity::text = 'high' THEN ds.patient_id END) as high_risk_cases,
        COUNT(DISTINCT CASE WHEN md.severity::text = 'medium' THEN ds.patient_id END) as medium_risk_cases,
        COUNT(DISTINCT CASE WHEN md.severity::text = 'low' THEN ds.patient_id END) as low_risk_cases,
        ROUND(AVG(EXTRACT(YEAR FROM AGE(p.birth_date)))::numeric, 1) as avg_age,
        COUNT(DISTINCT CASE WHEN LOWER(p.gender::text) IN ('male', 'm') THEN p.id END) as male_patients,
        COUNT(DISTINCT CASE WHEN LOWER(p.gender::text) IN ('female', 'f') THEN p.id END) as female_patients
    FROM patients p
    LEFT JOIN diagnostic_sessions ds ON p.id = ds.patient_id
    LEFT JOIN medical_diagnoses md ON ds.final_diagnosis_id = md.diagnosis_id
)
SELECT json_build_object(
    'metadata', json_build_object(
        'organizationName', 'MediCloud',
        'reportDate', CURRENT_DATE::text,
        'generatedAt', NOW()::text,
        'reportPeriod', 'Q1 2026',
        'version', '1.0',
        'totalPatients', (SELECT total_patients FROM overall_stats)
    ),
    'statistics', json_build_object(
        'totalPatients', (SELECT total_patients FROM overall_stats),
        'totalCriticalCases', (SELECT critical_cases FROM overall_stats),
        'totalHighRiskCases', (SELECT high_risk_cases FROM overall_stats),
        'totalMediumRiskCases', (SELECT medium_risk_cases FROM overall_stats),
        'totalLowRiskCases', (SELECT low_risk_cases FROM overall_stats),
        'averageAge', (SELECT avg_age FROM overall_stats),
        'malePatients', (SELECT male_patients FROM overall_stats),
        'femalePatients', (SELECT female_patients FROM overall_stats),
        'trend', 'increasing'
    ),
    'charts', json_build_object(
        'patientAgeDistribution', json_build_object(
            'chartTitle', 'Patient Age Distribution',
            'chartType', 'bar_chart',
            'figureNumber', 'Figure 1',
            'metadata', json_build_object(
                'xAxisLabel', 'Age Group',
                'yAxisLabel', 'Number of Patients'
            ),
            'data', (
                SELECT json_agg(
                    json_build_object(
                        'ageGroup', age_group,
                        'male', male,
                        'female', female,
                        'total', total,
                        'percentage', percentage
                    )
                )
                FROM patient_age_distribution
            )
        ),
        'patientGenderDistribution', json_build_object(
            'chartTitle', 'Patients Gender Distribution',
            'chartType', 'donut_chart',
            'figureNumber', 'Figure 2',
            'summary', json_build_object(
                'totalPatients', (SELECT final_total FROM gender_totals)
            ),
            'data', (
                SELECT json_agg(
                    json_build_object(
                        'gender', gender_text,
                        'count', gender_count,
                        'percentage', ROUND(((gender_count::float / (SELECT final_total FROM gender_totals)) * 100)::numeric, 1),
                        'color', CASE 
                            WHEN gender_text = 'Male' THEN '#1976D2'
                            WHEN gender_text = 'Female' THEN '#E91E63'
                            ELSE '#757575'
                        END
                    )
                )
                FROM gender_distribution
            )
        ),
        'severityDistributionByQuarter', json_build_object(
            'chartTitle', 'Severity Distribution by Quarter Period',
            'chartType', 'stacked_bar_chart',
            'figureNumber', 'Figure 3',
            'data', (
                SELECT json_agg(
                    json_build_object(
                        'period', period_label,
                        'totalPatients', total_in_period,
                        'distribution', (
                            SELECT json_agg(
                                json_build_object(
                                    'status', INITCAP(overall_severity),
                                    'count', status_count,
                                    'percentage', ROUND((status_count::numeric / total_in_period) * 100, 1),
                                    'color', CASE 
                                        WHEN LOWER(overall_severity) = 'low' THEN '#4CAF50'
                                        WHEN LOWER(overall_severity) = 'medium' THEN '#FFA726'
                                        WHEN LOWER(overall_severity) = 'high' THEN '#FF7043'
                                        WHEN LOWER(overall_severity) = 'critical' THEN '#D32F2F'
                                        ELSE '#757575'
                                    END
                                )
                            )
                            FROM severity_stats s2 WHERE s2.period_label = s1.period_label
                        )
                    )
                )
                FROM (SELECT DISTINCT period_label, total_in_period FROM severity_stats) s1
            )
        ),
        'heartConditionDistribution', json_build_object(
            'chartTitle', 'Heart Condition Distribution',
            'chartType', 'horizontal_bar_chart',
            'figureNumber', 'Figure 4',
            'data', (
                SELECT json_agg(
                    json_build_object(
                        'diagnosis', diagnosis,
                        'severity', severity,
                        'patients', patients,
                        'percentage', percentage,
                        'avgAge', avgAge,
                        'color', color
                    ) ORDER BY patients DESC
                )
                FROM diagnosis_stats
            ),
            'summary', json_build_object(
                'totalPatients', (SELECT SUM(patients) FROM diagnosis_stats)
            )
        )
    )
);
$function$;