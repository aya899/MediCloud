-- =============================================================================
-- Function: public.get_insurance_claim_daily
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_insurance_claim_daily(p_patient_id uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
BEGIN
  RETURN (
    SELECT json_build_object(
      'summary', json_build_object(
        'patient_name', pat.first_name||' '||pat.last_name,
        'report_date',  TO_CHAR(CURRENT_DATE-1,'DD Mon YYYY'),
        'total_claims', COUNT(ic.id),
        'approved',     COUNT(ic.id) FILTER(WHERE ic.status='approved'),
        'rejected',     COUNT(ic.id) FILTER(WHERE ic.status='rejected'),
        'pending',      COUNT(ic.id) FILTER(WHERE ic.status='pending')
      ),
      'chart_data', (
        SELECT json_agg(json_build_object('label',INITCAP(ic2.status),'value',COUNT(*)))
        FROM insurance_claims ic2
        WHERE ic2.patient_id=p_patient_id AND ic2.updated_at>=NOW()-INTERVAL '24 hours'
        GROUP BY ic2.status
      ),
      'rows', (
        SELECT json_agg(json_build_object(
          'provider', ip.name,'hospital',h.name,
          'amount',   ic3.amount,
          'status',   INITCAP(ic3.status),
          'reason',   COALESCE(ic3.rejection_reason,'—'),
          'updated',  TO_CHAR(ic3.updated_at,'HH24:MI')
        ) ORDER BY ic3.updated_at DESC)
        FROM insurance_claims ic3
        LEFT JOIN insurance_providers ip ON ip.id=ic3.provider_id
        LEFT JOIN hospitals h            ON h.id=ic3.hospital_id
        WHERE ic3.patient_id=p_patient_id AND ic3.updated_at>=NOW()-INTERVAL '24 hours'
      )
    )
    FROM patients pat
    LEFT JOIN insurance_claims ic ON ic.patient_id=pat.id AND ic.updated_at>=NOW()-INTERVAL '24 hours'
    WHERE pat.id=p_patient_id GROUP BY pat.first_name,pat.last_name
  );
END;$function$;