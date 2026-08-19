-- =============================================================================
-- Function: public.get_insurance_eligibility
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_insurance_eligibility(p_patient_id uuid)
 RETURNS json
 LANGUAGE plpgsql
AS $function$
DECLARE v_result JSON;
BEGIN
  SELECT json_build_object(
    'summary', json_build_object(
      'patient_name',     pat.first_name || ' ' || pat.last_name,
      'insurance_number', pic.insurance_number,
      'provider',         ip.name,
      'plan_type',        INITCAP(pic.plan_type),
      'is_active',        pic.is_active,
      'coverage_start',   TO_CHAR(pic.coverage_start_date, 'DD Mon YYYY'),
      'coverage_end',     TO_CHAR(pic.coverage_end_date, 'DD Mon YYYY'),
      'subscriber_type',  INITCAP(pic.subscriber_type)
    ),
    'chart_data', COALESCE((
      SELECT json_agg(json_build_object('label', INITCAP(cd.approval_status), 'value', cd.cnt))
      FROM (
        SELECT approval_status, COUNT(*) AS cnt
        FROM insurance_claims
        WHERE patient_id = p_patient_id
          AND created_at >= NOW() - INTERVAL '12 months'
        GROUP BY approval_status
      ) cd
    ), '[]'::json),
    'rows', COALESCE((
      SELECT json_agg(r ORDER BY r.created_at DESC)
      FROM (
        SELECT
          json_build_object(
            'date',     TO_CHAR(ic.created_at AT TIME ZONE 'Africa/Cairo', 'DD Mon YYYY'),
            'amount',   ic.estimated_cost,
            'status',   INITCAP(ic.approval_status),
            'reason',   COALESCE(ic.reason_code, '—')
          ) AS r_json,
          ic.created_at
        FROM insurance_claims ic
        WHERE ic.patient_id = p_patient_id
        ORDER BY ic.created_at DESC
        LIMIT 12
      ) AS r(r_json, created_at)
    ), '[]'::json)
  )
  INTO v_result
  FROM patients pat
  JOIN patient_insurance_coverage pic ON pic.patient_id = pat.id AND pic.is_active = TRUE
  JOIN insurance_providers ip ON ip.id = pic.provider_id
  WHERE pat.id = p_patient_id;

  RETURN v_result;
END;
$function$;