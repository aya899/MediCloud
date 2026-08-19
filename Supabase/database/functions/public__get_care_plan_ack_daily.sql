-- =============================================================================
-- Function: public.get_care_plan_ack_daily
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_care_plan_ack_daily(p_doctor_id uuid)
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
      'total_plans',   stats.total_plans,
      'total_signed',  stats.total_signed,
      'still_pending', stats.still_pending
    ),
    'rows', COALESCE((
      SELECT json_agg(
        json_build_object(
          'patient',        pat.first_name || ' ' || pat.last_name,
          'plan_created',   TO_CHAR(cp.created_at AT TIME ZONE 'Africa/Cairo', 'DD Mon YYYY HH12:MI AM'),
          'acknowledged_at',CASE WHEN cp.acknowledged_at IS NOT NULL
                                 THEN TO_CHAR(cp.acknowledged_at AT TIME ZONE 'Africa/Cairo', 'DD Mon YYYY HH12:MI AM')
                                 ELSE '—' END,
          'status',         CASE WHEN cp.is_acknowledged THEN 'Acknowledged' ELSE 'Pending' END
        )
        ORDER BY cp.created_at DESC
      )
      FROM care_plans cp
      JOIN patients pat ON pat.id = cp.patient_id
      WHERE cp.doctor_id = p_doctor_id
    ), '[]'::json)
  )
  INTO v_result
  FROM doctors doc
  LEFT JOIN LATERAL (
    SELECT
      COUNT(*)                                          AS total_plans,
      COUNT(*) FILTER (WHERE is_acknowledged = TRUE)   AS total_signed,
      COUNT(*) FILTER (WHERE is_acknowledged = FALSE)  AS still_pending
    FROM care_plans
    WHERE doctor_id = p_doctor_id
  ) stats ON TRUE
  WHERE doc.doctor_id = p_doctor_id;

  RETURN v_result;
END;
$function$;