-- =============================================================================
-- Function: public.get_patient_daily_reports
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_patient_daily_reports(p_patient_id uuid)
 RETURNS TABLE(report_id uuid, report_date date, pdf_url text, created_at timestamp with time zone)
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
BEGIN
    RETURN QUERY SELECT id as report_id, r.report_date, r.pdf_url, r.created_at
    FROM public.patient_daily_reports r
    WHERE r.patient_id = p_patient_id ORDER BY r.created_at DESC;
END;
$function$;