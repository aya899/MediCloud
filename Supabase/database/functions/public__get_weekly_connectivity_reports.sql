-- =============================================================================
-- Function: public.get_weekly_connectivity_reports
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_weekly_connectivity_reports(p_hospital_id text, p_year integer DEFAULT NULL::integer, p_month integer DEFAULT NULL::integer)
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
        m.hospital_id = p_hospital_id
        AND m.report_type = 'connectivity'
        AND (p_year IS NULL OR EXTRACT(YEAR FROM m.created_at) = p_year)
        AND (p_month IS NULL OR EXTRACT(MONTH FROM m.created_at) = p_month)
    ORDER BY m.created_at DESC;
END;
$function$;