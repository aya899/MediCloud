-- =============================================================================
-- Function: public.get_population_health_reports_json
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_population_health_reports_json()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    v_result JSON;
BEGIN
    SELECT json_agg(
        json_build_object(
            'report_date', DATE(created_at),
            'pdf_url', file_url,
            'created_at', created_at,
            'report_type', report_type
        ) ORDER BY created_at DESC
    ) INTO v_result
    FROM system_reports
    WHERE report_type = 'population' OR report_type = 'population_health';

    RETURN COALESCE(v_result, '[]'::json);
END;
$function$;