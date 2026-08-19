-- =============================================================================
-- Function: public.get_insurance_auth_report
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_insurance_auth_report()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
BEGIN
    RETURN json_build_object(
        'summary', (
            SELECT json_build_object(
                'count', COUNT(*),
                'total_cost', COALESCE(SUM(estimated_cost), 0)
            )
            FROM insurance_claims
        ),
        'auths', (
            SELECT COALESCE(json_agg(json_build_object(
                'c_id',  'CLM-' || claim_id,
                'p_id',  '#P-' || SUBSTRING(patient_id::text, 1, 5),
                'proc',  COALESCE(procedure_name, 'N/A'),
                'cost',  COALESCE(estimated_cost, 0),
                'time',  TO_CHAR(created_at AT TIME ZONE 'Africa/Cairo', 'HH24:MI')
            ) ORDER BY created_at DESC), '[]'::json)
            FROM insurance_claims
        )
    );
END;
$function$;