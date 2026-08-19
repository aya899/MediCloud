-- =============================================================================
-- Function: public.get_patient_reports
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_patient_reports(p_patient_id uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    v_result JSON;
BEGIN
    -- تجميع التقارير في شكل JSON Array
    SELECT json_agg(
        json_build_object(
            'report_date', report_date,
            'pdf_url', pdf_url,
            'created_at', created_at
        ) ORDER BY report_date DESC
    ) INTO v_result
    FROM patient_daily_reports
    WHERE patient_id = p_patient_id;

    -- لو مفيش تقارير، رجع مصفوفة فاضية بدل Null
    RETURN COALESCE(v_result, '[]'::json);
END;
$function$;