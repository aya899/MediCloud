-- =============================================================================
-- Function: public.get_lab_result_daily
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_lab_result_daily(p_doctor_id uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE v_result JSON;
BEGIN
  SELECT json_build_object(
    'summary', json_build_object(
      'doctor_name',   'Dr. ' || doc.first_name || ' ' || doc.last_name,
      'report_date',   TO_CHAR((CURRENT_TIMESTAMP AT TIME ZONE 'Africa/Cairo') - INTERVAL '1 day', 'DD Mon YYYY'),
      'total_results', stats.total_results,
      'cardiac',       stats.cardiac,
      'blood',         stats.blood,
      'general',       stats.general
    ),
    'chart_data', COALESCE((
      SELECT json_agg(json_build_object('label', INITCAP(cd.category), 'value', cd.cnt))
      FROM (
        SELECT ltt2.category, COUNT(*) AS cnt
        FROM lab_results lr2
        JOIN lab_test_types ltt2 ON ltt2.id = lr2.test_type_id
        WHERE lr2.doctor_id = p_doctor_id
        GROUP BY ltt2.category
      ) cd
    ), '[]'::json),
    'rows', COALESCE((
      SELECT json_agg(
        json_build_object(
          'time',     TO_CHAR(lr3.tested_at AT TIME ZONE 'Africa/Cairo', 'DD Mon HH12:MI AM'),
          'patient',  pat.first_name || ' ' || pat.last_name,
          'test',     ltt3.name,
          'category', INITCAP(ltt3.category),
          'unit',     COALESCE(ltt3.unit, '—'),
          'hospital', lr3.hospital_id,
          'pdf_url',  lr3.pdf_url
        )
        ORDER BY lr3.tested_at DESC
      )
      FROM lab_results lr3
      JOIN lab_test_types ltt3 ON ltt3.id  = lr3.test_type_id
      JOIN patients       pat  ON pat.id   = lr3.patient_id
      WHERE lr3.doctor_id = p_doctor_id
    ), '[]'::json)
  )
  INTO v_result
  FROM doctors doc
  LEFT JOIN LATERAL (
    SELECT
      COUNT(*)                                                     AS total_results,
      COUNT(*) FILTER (WHERE ltt.category = 'cardiac')            AS cardiac,
      COUNT(*) FILTER (WHERE ltt.category = 'blood')              AS blood,
      COUNT(*) FILTER (WHERE ltt.category = 'general')            AS general
    FROM lab_results lr
    JOIN lab_test_types ltt ON ltt.id = lr.test_type_id
    WHERE lr.doctor_id = p_doctor_id
  ) stats ON TRUE
  WHERE doc.doctor_id = p_doctor_id;

  RETURN v_result;
END;
$function$;