-- =============================================================================
-- Function: public.get_daily_heart_stats
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_daily_heart_stats(p_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
AS $function$
DECLARE
    result JSONB;
BEGIN
    SELECT jsonb_build_object(
        'avg_hr', ROUND(AVG(heart_rate)::numeric, 1),
        'min_hr', MIN(heart_rate),
        'max_hr', MAX(heart_rate),
        'critical_count', COUNT(*) FILTER (WHERE reading_status = 'critical'),
        'report_date', CURRENT_DATE
    )
    INTO result
    FROM heart_health_readings
    WHERE patient_id = p_id 
      AND created_at >= NOW() - INTERVAL '24 hours';

    RETURN COALESCE(result, jsonb_build_object('avg_hr', 0, 'min_hr', 0, 'max_hr', 0, 'critical_count', 0));
END;
$function$;