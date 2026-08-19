-- =============================================================================
-- Function: public.get_insurance_auth_report_daily
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_insurance_auth_report_daily()
 RETURNS json
 LANGUAGE plpgsql
AS $function$
DECLARE
    result json;
BEGIN
    SELECT json_build_object(
        'summary', (
            SELECT json_build_object(
                'count', COUNT(*),
                'total_cost', COALESCE(SUM(estimated_cost), 0)
            ) FROM insurance_claims 
            WHERE submission_date >= NOW() - INTERVAL '1 day'
        ),
        'auths', (
            SELECT json_agg(
                json_build_object(
                    'c_id', claim_number,
                    'proc', procedure_name,
                    'cost', estimated_cost,
                    'time', to_char(submission_date, 'HH24:MI'), 
                    'status', status,
                    'h_rate', floor(random() * (120 - 70 + 1) + 70)
                )
            )
            FROM (SELECT * FROM insurance_claims WHERE submission_date >= NOW() - INTERVAL '1 day' ORDER BY submission_date DESC) sorted_claims
        )
    ) INTO result;
    RETURN result;
END;
$function$;