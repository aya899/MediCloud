-- =============================================================================
-- Function: public.trigger_all_daily_reports
-- =============================================================================

CREATE OR REPLACE FUNCTION public.trigger_all_daily_reports()
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    patient_record RECORD;
    v_url TEXT;
BEGIN
    v_url := 'https://bbqgvoxvrojhcykbrvcn.supabase.co/functions/v1/clinical-status-report?pdf=true&patient_id=';
    FOR patient_record IN SELECT id FROM public.patients LOOP
        PERFORM net.http_get(url := v_url || patient_record.id::text);
    END LOOP;
END;
$function$;