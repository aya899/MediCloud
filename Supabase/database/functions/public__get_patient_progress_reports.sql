-- =============================================================================
-- Function: public.get_patient_progress_reports
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_patient_progress_reports(p_patient_id uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
  v_result json;
BEGIN
  SELECT json_agg(
    json_build_object(
      'id',          id,
      'title',       title,
      'report_type', report_type,
      'file_url',    file_url,
      'created_at',  created_at
    ) ORDER BY created_at DESC
  ) INTO v_result
  FROM system_reports
  WHERE patient_id = p_patient_id;

  RETURN COALESCE(v_result, '[]'::json);
END;
$function$;