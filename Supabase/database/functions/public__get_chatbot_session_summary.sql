-- =============================================================================
-- Function: public.get_chatbot_session_summary
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_chatbot_session_summary(p_patient_id uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE v_result JSON;
BEGIN
  SELECT json_build_object(
    'summary', json_build_object(
      'patient_name',     pat.first_name || ' ' || pat.last_name,
      'report_date',      TO_CHAR((CURRENT_TIMESTAMP AT TIME ZONE 'Africa/Cairo') - INTERVAL '1 day', 'DD Mon YYYY'),
      'total_sessions',   stats.total_sessions,
      'red_flag_sessions',stats.red_flag_sessions,
      'top_diagnosis',    stats.top_diagnosis
    ),
    'chart_data', COALESCE((
      SELECT json_agg(json_build_object('label', cd.diagnosis_name, 'value', cd.cnt))
      FROM (
        SELECT COALESCE(md.diagnosis_name, 'Unknown') AS diagnosis_name, COUNT(*) AS cnt
        FROM diagnostic_sessions ds2
        LEFT JOIN medical_diagnoses md ON md.diagnosis_id = ds2.final_diagnosis_id
        WHERE ds2.patient_id = p_patient_id
          AND ds2.started_at >= NOW() AT TIME ZONE 'Africa/Cairo' - INTERVAL '24 hours'
        GROUP BY md.diagnosis_name
      ) cd
    ), '[]'::json),
    'rows', COALESCE((
      SELECT json_agg(
        json_build_object(
          'time',      TO_CHAR(ds3.started_at AT TIME ZONE 'Africa/Cairo', 'HH12:MI AM'),
          'diagnosis', COALESCE(md2.diagnosis_name, '—'),
          'severity',  INITCAP(ds3.overall_severity::text),
          'confidence',CASE WHEN ds3.probability_score IS NOT NULL
                            THEN ROUND((ds3.probability_score * 100)::numeric, 1)::text || '%'
                            ELSE '—' END,
          'red_flag',  CASE WHEN ds3.status = 'emergency_stop' THEN 'Yes' ELSE 'No' END
        )
        ORDER BY ds3.started_at DESC
      )
      FROM diagnostic_sessions ds3
      LEFT JOIN medical_diagnoses md2 ON md2.diagnosis_id = ds3.final_diagnosis_id
      WHERE ds3.patient_id = p_patient_id
        AND ds3.started_at >= NOW() AT TIME ZONE 'Africa/Cairo' - INTERVAL '24 hours'
    ), '[]'::json)
  )
  INTO v_result
  FROM patients pat
  LEFT JOIN LATERAL (
    SELECT
      COUNT(*)                                                    AS total_sessions,
      COUNT(*) FILTER (WHERE status = 'emergency_stop')          AS red_flag_sessions,
      (
        SELECT COALESCE(md_top.diagnosis_name, 'N/A')
        FROM diagnostic_sessions ds_top
        LEFT JOIN medical_diagnoses md_top ON md_top.diagnosis_id = ds_top.final_diagnosis_id
        WHERE ds_top.patient_id = p_patient_id
          AND ds_top.started_at >= NOW() AT TIME ZONE 'Africa/Cairo' - INTERVAL '24 hours'
          AND md_top.diagnosis_name IS NOT NULL
        GROUP BY md_top.diagnosis_name
        ORDER BY COUNT(*) DESC
        LIMIT 1
      ) AS top_diagnosis
    FROM diagnostic_sessions
    WHERE patient_id = p_patient_id
      AND started_at >= NOW() AT TIME ZONE 'Africa/Cairo' - INTERVAL '24 hours'
  ) stats ON TRUE
  WHERE pat.id = p_patient_id;

  RETURN v_result;
END;
$function$;