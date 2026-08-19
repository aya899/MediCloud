-- =============================================================================
-- Function: public.get_patient_full_reports
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_patient_full_reports(p_patient_id uuid, p_year integer DEFAULT NULL::integer, p_month integer DEFAULT NULL::integer)
 RETURNS TABLE(id integer, report_title text, storage_file_path text, created_at timestamp with time zone)
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
BEGIN
    RETURN QUERY
    SELECT 
        m.id,
        m.title,
        m.file_url,
        m.created_at
    FROM system_reports m
    WHERE 
        m.patient_id = p_patient_id
        AND m.report_type = 'patient_full'
        AND (p_year IS NULL OR EXTRACT(YEAR FROM m.created_at) = p_year)
        AND (p_month IS NULL OR EXTRACT(MONTH FROM m.created_at) = p_month)
    ORDER BY m.created_at DESC;
END;
$function$;