-- =============================================================================
-- Function: public.get_insurance_claim_status
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_insurance_claim_status(p_patient_id uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE v_result JSON;
BEGIN
  SELECT json_build_object(
    'summary', json_build_object(
      'patient_name',   pat.first_name || ' ' || pat.last_name,
      'hospital',       h.name,
      'provider',       ip.name,
      'plan_type',      pic.plan_type,
      'insurance_no',   pic.insurance_number,
      'report_date',    TO_CHAR((CURRENT_TIMESTAMP AT TIME ZONE 'Africa/Cairo'), 'DD Mon YYYY'),
      'total_claims',   stats.total_claims,
      'approved',       stats.approved,
      'pending',        stats.pending,
      'rejected',       stats.rejected,
      'total_cost',     stats.total_cost
    ),
    'chart_data', COALESCE((
      SELECT json_agg(json_build_object('label', cd.status, 'value', cd.cnt))
      FROM (
        SELECT INITCAP(approval_status) AS status, COUNT(*) AS cnt
        FROM insurance_claims
        WHERE patient_id = p_patient_id
        GROUP BY INITCAP(approval_status)
      ) cd
    ), '[]'::json),
    'rows', COALESCE((
      SELECT json_agg(
        json_build_object(
          'time',        TO_CHAR(ic.submission_date AT TIME ZONE 'Africa/Cairo', 'DD Mon YYYY HH12:MI AM'),
          'claim_no',    ic.claim_number,
          'procedure',   ic.procedure_name,
          'cost',        ic.estimated_cost,
          'status',      INITCAP(ic.approval_status),
          'reason_code', COALESCE(ic.reason_code, '—')
        )
        ORDER BY ic.submission_date DESC
      )
      FROM insurance_claims ic
      WHERE ic.patient_id = p_patient_id
    ), '[]'::json)
  )
  INTO v_result
  FROM patients pat
  LEFT JOIN hospitals h                ON h.hospital_id  = pat.assigned_hospital_id
  LEFT JOIN patient_insurance_coverage pic ON pic.patient_id = p_patient_id AND pic.is_active = TRUE
  LEFT JOIN insurance_providers ip     ON ip.id = pic.provider_id
  LEFT JOIN LATERAL (
    SELECT
      COUNT(*)                                                             AS total_claims,
      COUNT(*) FILTER (WHERE INITCAP(approval_status) = 'Approved')       AS approved,
      COUNT(*) FILTER (WHERE INITCAP(approval_status) = 'Pending')        AS pending,
      COUNT(*) FILTER (WHERE INITCAP(approval_status) = 'Rejected')       AS rejected,
      COALESCE(SUM(estimated_cost), 0)                                    AS total_cost
    FROM insurance_claims
    WHERE patient_id = p_patient_id
  ) stats ON TRUE
  WHERE pat.id = p_patient_id;

  RETURN v_result;
END;
$function$;