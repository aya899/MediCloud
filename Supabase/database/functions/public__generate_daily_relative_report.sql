-- =============================================================================
-- Function: public.generate_daily_relative_report
-- =============================================================================

CREATE OR REPLACE FUNCTION public.generate_daily_relative_report(p_patient_id uuid)
 RETURNS text
 LANGUAGE plpgsql
AS $function$
DECLARE
    daily_summary TEXT;
    avg_hr DECIMAL;
    max_hr DECIMAL;
    min_hr DECIMAL;
    critical_count INT;
BEGIN
    -- Get the average pulse
    SELECT 
        ROUND(AVG(heart_rate), 1), 
        MAX(heart_rate), 
        MIN(heart_rate),
        COUNT(*) FILTER (WHERE reading_status = 'critical')
    INTO avg_hr, max_hr, min_hr, critical_count
    FROM heart_health_readings
    WHERE patient_id = p_patient_id AND created_at >= NOW() - INTERVAL '24 hours';

    -- drafting the text of the message
    daily_summary := 'Daily Heart Health Report' || E'\n' ||
                     '---------------------------' || E'\n' ||
                     'Avg Heart Rate: ' || COALESCE(avg_hr::TEXT, 'N/A') || ' bpm' || E'\n' ||
                     'Range (Min-Max): ' || COALESCE(min_hr::TEXT, '0') || ' - ' || COALESCE(max_hr::TEXT, '0') || ' bpm' || E'\n' ||
                     'Critical Alerts: ' || critical_count || ' detected.';

    RETURN daily_summary;
END;
$function$;