-- =============================================================================
-- Function: public.get_universal_reports_json
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_universal_reports_json(p_patient_id uuid DEFAULT NULL::uuid, p_hospital_id text DEFAULT NULL::text, p_report_type text DEFAULT NULL::text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    v_result JSON;
BEGIN
    SELECT json_agg(
        json_build_object(
            'id', id,
            'report_date', DATE(created_at),
            'pdf_url', file_url,
            'title', title,
            'report_type', report_type,
            'created_at', created_at,
            'patient_id', patient_id,
            'hospital_id', hospital_id
        ) ORDER BY created_at DESC
    ) INTO v_result
    FROM system_reports
    WHERE (p_patient_id IS NULL OR patient_id = p_patient_id)
      AND (p_hospital_id IS NULL OR hospital_id = p_hospital_id)
      AND (p_report_type IS NULL OR report_type = p_report_type);

    RETURN COALESCE(v_result, '[]'::json);
END;
$function$;