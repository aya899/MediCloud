-- =============================================================================
-- Function: public.generate_global_health_report
-- =============================================================================

CREATE OR REPLACE FUNCTION public.generate_global_health_report()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE _quarter_start DATE := date_trunc('quarter', CURRENT_DATE)::date;
_quarter_end DATE := (
  date_trunc('quarter', CURRENT_DATE) + INTERVAL '3 months'
)::date;
_quarter_label TEXT;
_age_distribution jsonb;
_gender_distribution jsonb;
_severity_distribution jsonb;
_heart_condition jsonb;
_heart_rate_by_age jsonb;
_reported_symptoms jsonb;
_symptom_trend jsonb;
_emergency_events jsonb;
_ai_usage_stats jsonb;
_cases_by_hospital jsonb;
BEGIN -- Build quarter label like "Q2 2026 (Apr - Jun 2026)"
_quarter_label := 'Q' || EXTRACT(
  QUARTER
  FROM _quarter_start
)::text || ' ' || EXTRACT(
  YEAR
  FROM _quarter_start
)::text || ' (' || TO_CHAR(_quarter_start, 'Mon') || ' - ' || TO_CHAR(_quarter_end - INTERVAL '1 day', 'Mon YYYY') || ')';
-- ============================================================
-- Chart 1: Age Distribution by Gender
-- ============================================================
SELECT jsonb_build_object(
    'chart_id',
    'age_distribution',
    'chart_name',
    'Age Distribution of Heart Disease Patients',
    'data',
    COALESCE(
      jsonb_agg(
        jsonb_build_object(
          'age_group',
          age_group,
          'male',
          male_count,
          'female',
          female_count,
          'total',
          total_count,
          'percentage',
          percentage
        )
        ORDER BY age_order
      ),
      '[]'::jsonb
    )
  ) INTO _age_distribution
FROM (
    SELECT CASE
        WHEN age BETWEEN 18 AND 30 THEN '18-30'
        WHEN age BETWEEN 31 AND 40 THEN '31-40'
        WHEN age BETWEEN 41 AND 50 THEN '41-50'
        WHEN age BETWEEN 51 AND 60 THEN '51-60'
        WHEN age BETWEEN 61 AND 70 THEN '61-70'
        ELSE '71+'
      END as age_group,
      CASE
        WHEN age BETWEEN 18 AND 30 THEN 1
        WHEN age BETWEEN 31 AND 40 THEN 2
        WHEN age BETWEEN 41 AND 50 THEN 3
        WHEN age BETWEEN 51 AND 60 THEN 4
        WHEN age BETWEEN 61 AND 70 THEN 5
        ELSE 6
      END as age_order,
      COUNT(*) FILTER (
        WHERE gender::text ILIKE 'male'
      ) as male_count,
      COUNT(*) FILTER (
        WHERE gender::text ILIKE 'female'
      ) as female_count,
      COUNT(*) as total_count,
      ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 1) as percentage
    FROM patients
      CROSS JOIN LATERAL (
        SELECT EXTRACT(
            YEAR
            FROM age(CURRENT_DATE, birth_date)
          )::integer as age
      ) ages
    WHERE birth_date IS NOT NULL
    GROUP BY age_group,
      age_order
  ) sub;
-- ============================================================
-- Chart 2: Gender Distribution
-- ============================================================
SELECT jsonb_build_object(
    'chart_id',
    'gender_distribution',
    'chart_name',
    'Patients Gender Distribution',
    'data',
    COALESCE(
      jsonb_agg(
        jsonb_build_object(
          'gender',
          gender::text,
          'count',
          count,
          'percentage',
          percentage
        )
      ),
      '[]'::jsonb
    )
  ) INTO _gender_distribution
FROM (
    SELECT gender,
      COUNT(*) as count,
      ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 1) as percentage
    FROM patients
    WHERE gender IS NOT NULL
    GROUP BY gender
  ) sub;
-- ============================================================
-- Chart 3: Severity Distribution
-- ============================================================
SELECT jsonb_build_object(
    'chart_id',
    'severity_distribution',
    'chart_name',
    'Patient Severity Distribution',
    'data',
    COALESCE(
      jsonb_agg(
        jsonb_build_object(
          'severity',
          severity::text,
          'count',
          count,
          'percentage',
          percentage
        )
      ),
      '[]'::jsonb
    )
  ) INTO _severity_distribution
FROM (
    SELECT overall_severity as severity,
      COUNT(*) as count,
      ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 1) as percentage
    FROM diagnostic_sessions
    WHERE overall_severity IS NOT NULL
      AND status = 'completed'
    GROUP BY overall_severity
  ) sub;
-- ============================================================
-- Chart 4: Heart Condition Distribution
-- ============================================================
SELECT jsonb_build_object(
    'chart_id',
    'heart_condition_distribution',
    'chart_name',
    'Heart Condition Distribution',
    'data',
    COALESCE(
      jsonb_agg(
        jsonb_build_object(
          'diagnosis',
          diagnosis_name,
          'severity',
          severity::text,
          'patients',
          patient_count,
          'percentage',
          percentage,
          'avg_age',
          avg_age
        )
        ORDER BY patient_count DESC
      ),
      '[]'::jsonb
    )
  ) INTO _heart_condition
FROM (
    SELECT md.diagnosis_name,
      md.severity,
      COUNT(DISTINCT ds.patient_id) as patient_count,
      ROUND(
        COUNT(DISTINCT ds.patient_id) * 100.0 / SUM(COUNT(DISTINCT ds.patient_id)) OVER(),
        1
      ) as percentage,
      ROUND(
        AVG(
          EXTRACT(
            YEAR
            FROM age(CURRENT_DATE, p.birth_date)
          )
        ),
        1
      ) as avg_age
    FROM diagnostic_sessions ds
      JOIN medical_diagnoses md ON ds.final_diagnosis_id = md.diagnosis_id
      LEFT JOIN patients p ON ds.patient_id = p.id
    WHERE ds.status = 'completed'
      AND ds.final_diagnosis_id IS NOT NULL
    GROUP BY md.diagnosis_name,
      md.severity
  ) sub;
-- ============================================================
-- Chart 5: Average Heart Rate by Age Group (Monthly Trend)
-- ============================================================
SELECT jsonb_build_object(
    'chart_id',
    'heart_rate_by_age',
    'chart_name',
    'Average Heart Rate by Age Group (Monthly Trend)',
    'data',
    COALESCE(
      jsonb_agg(
        jsonb_build_object(
          'age_group',
          age_group,
          'month1_avg',
          month1_avg,
          'month2_avg',
          month2_avg,
          'month3_avg',
          month3_avg,
          'quarter_avg',
          quarter_avg,
          'normal_range',
          '60-100'
        )
        ORDER BY age_order
      ),
      '[]'::jsonb
    )
  ) INTO _heart_rate_by_age
FROM (
    SELECT age_group,
      age_order,
      ROUND(
        AVG(
          CASE
            WHEN EXTRACT(
              MONTH
              FROM hr.created_at
            ) = EXTRACT(
              MONTH
              FROM _quarter_start
            ) THEN hr.heart_rate
          END
        )
      ) as month1_avg,
      ROUND(
        AVG(
          CASE
            WHEN EXTRACT(
              MONTH
              FROM hr.created_at
            ) = EXTRACT(
              MONTH
              FROM _quarter_start + INTERVAL '1 month'
            ) THEN hr.heart_rate
          END
        )
      ) as month2_avg,
      ROUND(
        AVG(
          CASE
            WHEN EXTRACT(
              MONTH
              FROM hr.created_at
            ) = EXTRACT(
              MONTH
              FROM _quarter_start + INTERVAL '2 months'
            ) THEN hr.heart_rate
          END
        )
      ) as month3_avg,
      ROUND(AVG(hr.heart_rate)) as quarter_avg
    FROM heart_health_readings hr
      JOIN patients p ON hr.patient_id = p.id
      CROSS JOIN LATERAL (
        SELECT CASE
            WHEN EXTRACT(
              YEAR
              FROM age(CURRENT_DATE, p.birth_date)
            ) BETWEEN 18 AND 30 THEN '18-30'
            WHEN EXTRACT(
              YEAR
              FROM age(CURRENT_DATE, p.birth_date)
            ) BETWEEN 31 AND 40 THEN '31-40'
            WHEN EXTRACT(
              YEAR
              FROM age(CURRENT_DATE, p.birth_date)
            ) BETWEEN 41 AND 50 THEN '41-50'
            WHEN EXTRACT(
              YEAR
              FROM age(CURRENT_DATE, p.birth_date)
            ) BETWEEN 51 AND 60 THEN '51-60'
            WHEN EXTRACT(
              YEAR
              FROM age(CURRENT_DATE, p.birth_date)
            ) BETWEEN 61 AND 70 THEN '61-70'
            ELSE '71+'
          END as age_group,
          CASE
            WHEN EXTRACT(
              YEAR
              FROM age(CURRENT_DATE, p.birth_date)
            ) BETWEEN 18 AND 30 THEN 1
            WHEN EXTRACT(
              YEAR
              FROM age(CURRENT_DATE, p.birth_date)
            ) BETWEEN 31 AND 40 THEN 2
            WHEN EXTRACT(
              YEAR
              FROM age(CURRENT_DATE, p.birth_date)
            ) BETWEEN 41 AND 50 THEN 3
            WHEN EXTRACT(
              YEAR
              FROM age(CURRENT_DATE, p.birth_date)
            ) BETWEEN 51 AND 60 THEN 4
            WHEN EXTRACT(
              YEAR
              FROM age(CURRENT_DATE, p.birth_date)
            ) BETWEEN 61 AND 70 THEN 5
            ELSE 6
          END as age_order
      ) ages
    WHERE hr.created_at >= _quarter_start
      AND hr.created_at < _quarter_end
      AND p.birth_date IS NOT NULL
      AND hr.heart_rate IS NOT NULL
    GROUP BY age_group,
      age_order
  ) sub;
-- ============================================================
-- Chart 6: Most Reported Symptoms
-- ============================================================
SELECT jsonb_build_object(
    'chart_id',
    'most_reported_symptoms',
    'chart_name',
    'Most Reported Symptoms (AI Chatbot Analysis)',
    'data',
    COALESCE(
      jsonb_agg(
        jsonb_build_object(
          'rank',
          rank,
          'symptom',
          question_text,
          'occurrences',
          occurrences,
          'percentage',
          percentage,
          'severity',
          severity
        )
        ORDER BY rank
      ),
      '[]'::jsonb
    )
  ) INTO _reported_symptoms
FROM (
    SELECT ROW_NUMBER() OVER (
        ORDER BY COUNT(*) DESC
      ) as rank,
      cq.question_text,
      COUNT(*) as occurrences,
      ROUND(
        COUNT(*) * 100.0 / NULLIF(
          (
            SELECT COUNT(DISTINCT id)
            FROM patients
          ),
          0
        ),
        1
      ) as percentage,
      CASE
        WHEN cq.question_text ILIKE '%chest pain%'
        OR cq.question_text ILIKE '%breath%'
        OR cq.question_text ILIKE '%irregular%'
        OR cq.question_text ILIKE '%cold sweat%'
        OR cq.question_text ILIKE '%jaw%'
        OR cq.question_text ILIKE '%neck pain%' THEN 'High'
        WHEN cq.question_text ILIKE '%fatigue%'
        OR cq.question_text ILIKE '%palpitation%'
        OR cq.question_text ILIKE '%dizz%'
        OR cq.question_text ILIKE '%swollen%' THEN 'Moderate'
        ELSE 'Low'
      END as severity
    FROM session_responses sr
      JOIN chatbot_questions cq ON sr.question_id = cq.question_id
    WHERE sr.answer = true
      AND sr.created_at >= _quarter_start
      AND sr.created_at < _quarter_end
    GROUP BY cq.question_text
    ORDER BY COUNT(*) DESC
    LIMIT 10
  ) sub;
-- ============================================================
-- Chart 7: Symptom Trend Over Quarter
-- ============================================================
SELECT jsonb_build_object(
    'chart_id',
    'symptom_trend',
    'chart_name',
    'Symptom Trend Over Quarter',
    'data',
    COALESCE(
      jsonb_agg(
        jsonb_build_object(
          'symptom',
          question_text,
          'month1',
          month1_count,
          'month2',
          month2_count,
          'month3',
          month3_count,
          'trend',
          trend
        )
        ORDER BY total_count DESC
      ),
      '[]'::jsonb
    )
  ) INTO _symptom_trend
FROM (
    SELECT cq.question_text,
      COUNT(*) FILTER (
        WHERE EXTRACT(
            MONTH
            FROM sr.created_at
          ) = EXTRACT(
            MONTH
            FROM _quarter_start
          )
      ) as month1_count,
      COUNT(*) FILTER (
        WHERE EXTRACT(
            MONTH
            FROM sr.created_at
          ) = EXTRACT(
            MONTH
            FROM _quarter_start + INTERVAL '1 month'
          )
      ) as month2_count,
      COUNT(*) FILTER (
        WHERE EXTRACT(
            MONTH
            FROM sr.created_at
          ) = EXTRACT(
            MONTH
            FROM _quarter_start + INTERVAL '2 months'
          )
      ) as month3_count,
      COUNT(*) as total_count,
      CASE
        WHEN COUNT(*) FILTER (
          WHERE EXTRACT(
              MONTH
              FROM sr.created_at
            ) = EXTRACT(
              MONTH
              FROM _quarter_start + INTERVAL '2 months'
            )
        ) > COUNT(*) FILTER (
          WHERE EXTRACT(
              MONTH
              FROM sr.created_at
            ) = EXTRACT(
              MONTH
              FROM _quarter_start
            )
        ) THEN 'Rising'
        WHEN COUNT(*) FILTER (
          WHERE EXTRACT(
              MONTH
              FROM sr.created_at
            ) = EXTRACT(
              MONTH
              FROM _quarter_start + INTERVAL '2 months'
            )
        ) < COUNT(*) FILTER (
          WHERE EXTRACT(
              MONTH
              FROM sr.created_at
            ) = EXTRACT(
              MONTH
              FROM _quarter_start
            )
        ) THEN 'Declining'
        ELSE 'Stable'
      END as trend
    FROM session_responses sr
      JOIN chatbot_questions cq ON sr.question_id = cq.question_id
    WHERE sr.answer = true
      AND sr.created_at >= _quarter_start
      AND sr.created_at < _quarter_end
    GROUP BY cq.question_text
    HAVING COUNT(*) >= 1
    ORDER BY total_count DESC
    LIMIT 5
  ) sub;
-- ============================================================
-- Chart 8: Emergency Events Summary
-- ============================================================
SELECT jsonb_build_object(
    'chart_id',
    'emergency_events',
    'chart_name',
    'Emergency Events Summary',
    'data',
    COALESCE(
      jsonb_agg(
        jsonb_build_object(
          'month',
          month_name,
          'total_emergencies',
          total_emergencies,
          'avg_response_time_min',
          avg_response_time,
          'hospital_admissions',
          hospital_admissions,
          'fatalities',
          fatalities
        )
        ORDER BY month_num
      ),
      '[]'::jsonb
    )
  ) INTO _emergency_events
FROM (
    SELECT EXTRACT(
        MONTH
        FROM ea.created_at
      ) as month_num,
      TRIM(TO_CHAR(ea.created_at, 'Month')) as month_name,
      COUNT(*) as total_emergencies,
      ROUND(
        AVG(
          EXTRACT(
            EPOCH
            FROM (ea.acknowledged_at - ea.created_at)
          ) / 60
        ),
        1
      ) as avg_response_time,
      COUNT(*) FILTER (
        WHERE ea.severity = 'critical'
      ) as hospital_admissions,
      0 as fatalities
    FROM emergency_alerts ea
    WHERE ea.created_at >= _quarter_start
      AND ea.created_at < _quarter_end
    GROUP BY EXTRACT(
        MONTH
        FROM ea.created_at
      ),
      TRIM(TO_CHAR(ea.created_at, 'Month'))
  ) sub;
-- ============================================================
-- Chart 9: AI Chatbot Usage Statistics
-- ============================================================
SELECT jsonb_build_object(
    'chart_id',
    'ai_usage_stats',
    'chart_name',
    'AI Chatbot Usage and Performance',
    'data',
    COALESCE(
      jsonb_agg(
        jsonb_build_object(
          'month',
          month_name,
          'total_conversations',
          total_conversations,
          'unique_patients',
          unique_patients,
          'avg_messages_per_conversation',
          avg_messages,
          'emergency_flags',
          emergency_flags,
          'confirmed_emergencies',
          confirmed_emergencies,
          'ai_accuracy_percent',
          ai_accuracy
        )
        ORDER BY month_num
      ),
      '[]'::jsonb
    )
  ) INTO _ai_usage_stats
FROM (
    SELECT EXTRACT(
        MONTH
        FROM ds.started_at
      ) as month_num,
      TRIM(TO_CHAR(ds.started_at, 'Month')) as month_name,
      COUNT(*) as total_conversations,
      COUNT(DISTINCT ds.patient_id) as unique_patients,
      ROUND(
        AVG(
          (
            SELECT COUNT(*)
            FROM session_responses sr
            WHERE sr.session_id = ds.session_id
          )
        ),
        1
      ) as avg_messages,
      COUNT(*) FILTER (
        WHERE ds.overall_severity IN ('high', 'critical')
      ) as emergency_flags,
      COUNT(*) FILTER (
        WHERE ds.doctor_decision = 'emergency_confirmed'
      ) as confirmed_emergencies,
      ROUND(
        COUNT(*) FILTER (
          WHERE ds.doctor_decision = 'emergency_confirmed'
        )::numeric * 100.0 / NULLIF(
          COUNT(*) FILTER (
            WHERE ds.overall_severity IN ('high', 'critical')
          ),
          0
        ),
        1
      ) as ai_accuracy
    FROM diagnostic_sessions ds
    WHERE ds.started_at >= _quarter_start
      AND ds.started_at < _quarter_end
      AND ds.trigger_source IN (
        'manual',
        'wearable_warning',
        'wearable_critical'
      )
    GROUP BY EXTRACT(
        MONTH
        FROM ds.started_at
      ),
      TRIM(TO_CHAR(ds.started_at, 'Month'))
  ) sub;
-- ============================================================
-- Chart 10: Cases by Hospital/Region
-- ============================================================
SELECT jsonb_build_object(
    'chart_id',
    'cases_by_hospital',
    'chart_name',
    'Cases by Hospital/Region',
    'data',
    COALESCE(
      jsonb_agg(
        jsonb_build_object(
          'hospital',
          hospital_name,
          'region',
          region,
          'patients',
          patient_count,
          'critical',
          critical_count,
          'emergencies',
          emergency_count,
          'avg_severity',
          avg_severity
        )
        ORDER BY patient_count DESC
      ),
      '[]'::jsonb
    )
  ) INTO _cases_by_hospital
FROM (
    SELECT h.name as hospital_name,
      h.city as region,
      COUNT(DISTINCT p.id) as patient_count,
      COUNT(DISTINCT p.id) FILTER (
        WHERE EXISTS (
            SELECT 1
            FROM diagnostic_sessions ds
            WHERE ds.patient_id = p.id
              AND ds.overall_severity = 'critical'
          )
      ) as critical_count,
      COUNT(DISTINCT ea.alert_id) as emergency_count,
      CASE
        WHEN AVG(
          CASE
            WHEN ds.overall_severity = 'low' THEN 1
            WHEN ds.overall_severity = 'medium' THEN 2
            WHEN ds.overall_severity = 'high' THEN 3
            WHEN ds.overall_severity = 'critical' THEN 4
          END
        ) < 2 THEN 'Low'
        WHEN AVG(
          CASE
            WHEN ds.overall_severity = 'low' THEN 1
            WHEN ds.overall_severity = 'medium' THEN 2
            WHEN ds.overall_severity = 'high' THEN 3
            WHEN ds.overall_severity = 'critical' THEN 4
          END
        ) < 2.5 THEN 'Moderate'
        ELSE 'High'
      END as avg_severity
    FROM hospitals h
      LEFT JOIN patients p ON p.assigned_hospital_id = h.hospital_id
      LEFT JOIN diagnostic_sessions ds ON ds.patient_id = p.id
      LEFT JOIN emergency_alerts ea ON ea.patient_id = p.id
    WHERE p.id IS NOT NULL
    GROUP BY h.name,
      h.city
    HAVING COUNT(DISTINCT p.id) > 0
  ) sub;
-- ============================================================
-- Return Master JSON
-- ============================================================
RETURN jsonb_build_object(
  'report_metadata',
  jsonb_build_object(
    'report_id',
    'WHO-' || EXTRACT(
      YEAR
      FROM _quarter_start
    )::text || '-Q' || EXTRACT(
      QUARTER
      FROM _quarter_start
    )::text || '-0042',
    'report_type',
    'Population Health Report',
    'report_subtitle',
    'Cardiovascular Disease Statistics',
    'period',
    _quarter_label,
    'generated_at',
    CURRENT_TIMESTAMP,
    'total_charts',
    10,
    'submitted_to',
    'World Health Organization (WHO)'
  ),
  'overview_stats',
  jsonb_build_object(
    'total_registered_patients',
    (SELECT COUNT(*)::int FROM public.patients),
    'new_patients_this_quarter',
    (
      SELECT COUNT(*)::int
      FROM public.patients
      WHERE created_at >= _quarter_start
        AND created_at < _quarter_end
    ),
    'active_monitored_patients',
    (
      SELECT COUNT(*)::int
      FROM public.patients
      WHERE assigned_doctor_id IS NOT NULL
    ),
    'total_hospitals',
    (SELECT COUNT(*)::int FROM public.hospitals),
    'total_doctors',
    (SELECT COUNT(*)::int FROM public.doctors),
    'wearable_devices_active',
    (
      SELECT COUNT(*)::int
      FROM public.wearable_devices
      WHERE status::text = 'online'
    ),
    'emergency_events_quarter',
    (
      SELECT COUNT(*)::int
      FROM public.emergency_alerts
      WHERE created_at >= _quarter_start
        AND created_at < _quarter_end
    ),
    'critical_cases_quarter',
    (
      SELECT COUNT(*)::int
      FROM public.diagnostic_sessions
      WHERE started_at >= _quarter_start
        AND started_at < _quarter_end
        AND overall_severity = 'critical'
    )
  ),
  'charts',
  jsonb_build_array(
    _age_distribution,
    _gender_distribution,
    _severity_distribution,
    _heart_condition,
    _heart_rate_by_age,
    _reported_symptoms,
    _symptom_trend,
    _emergency_events,
    _ai_usage_stats,
    _cases_by_hospital
  )
);
END;
$function$;