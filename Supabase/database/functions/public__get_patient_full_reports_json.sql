-- =============================================================================
-- Function: public.get_patient_full_reports_json
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_patient_full_reports_json(p_patient_id uuid)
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
            'report_date', DATE(created_at),
            'pdf_url', file_url,
            'created_at', created_at,
            'title', title,
            'report_type', report_type
        ) ORDER BY created_at DESC
    ) INTO v_result
    FROM system_reports
    WHERE patient_id = p_patient_id AND report_type = 'patient_full';

    -- لو مفيش تقارير، رجع مصفوفة فاضية بدل Null
    RETURN COALESCE(v_result, '[]'::json);
END;
$function$;