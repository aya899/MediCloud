-- =============================================================================
-- Function: public.get_weekly_connectivity_report
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_weekly_connectivity_report(p_hospital_id text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    result jsonb;
BEGIN
    WITH device_stats AS (
        -- 1. حساب أعداد الأجهزة وليس النسب المئوية لأن الكود بيحسب النسب
        SELECT 
            count(*) as total_devices,
            count(*) FILTER (WHERE w.status::text = 'online') as stable_online,
            -- حساب الأجهزة التي نسبة بطاريتها أقل من 20%
            count(*) FILTER (WHERE w.battery_level < 20) as low_battery, 
            count(*) FILTER (WHERE w.status::text = 'offline') as malfunctioning,
            -- تخصيص حالة deactivated كأجهزة في الصيانة (إن وجدت)
            count(*) FILTER (WHERE w.status::text = 'deactivated') as offline_repair
        FROM public.wearable_devices w
        LEFT JOIN public.patients p ON w.patient_id = p.id
        WHERE p_hospital_id IS NULL OR p.assigned_hospital_id = p_hospital_id
    ),
    weekly_stats AS (
        -- 2. حساب جودة البيانات والأخطاء لكل يوم من آخر 7 أيام مع الفلترة
        SELECT 
            to_char(d.day, 'Dy') as day_label,
            COALESCE(avg(CASE WHEN r.reading_status::text = 'normal' THEN 100 ELSE 70 END), 95) as avg_reliability,
            (SELECT count(*) FROM public.emergency_alerts e 
             JOIN public.patients p ON e.patient_id = p.id
             WHERE e.created_at::date = d.day AND (p_hospital_id IS NULL OR p.assigned_hospital_id = p_hospital_id)
            ) as error_triggers,
            d.day
        FROM generate_series(CURRENT_DATE - INTERVAL '6 days', CURRENT_DATE, '1 day') AS d(day)
        LEFT JOIN public.heart_health_readings r ON r.created_at::date = d.day
        LEFT JOIN public.patients p2 ON r.patient_id = p2.id
        WHERE (r.id IS NULL) OR (p_hospital_id IS NULL OR p2.assigned_hospital_id = p_hospital_id)
        GROUP BY d.day
        ORDER BY d.day ASC
    )
    SELECT 
        jsonb_build_object(
            'metadata', jsonb_build_object(
                'university', 'MTI Modern University - Computers & Artificial intelligence',
                'system_name', 'MediCloud',
                'report_title', 'Weekly Wearable Connectivity & Data Integrity Audit',
                'generated_at', to_char(now(), 'DD/MM/YYYY')
            ),
            'total_monitored_devices', (SELECT COALESCE(NULLIF(total_devices, 0), 1) FROM device_stats),
            'fleet_health', (
                SELECT jsonb_build_object(
                    'stable_online', stable_online,
                    'low_battery', low_battery,
                    'malfunctioning', malfunctioning,
                    'offline_repair', offline_repair
                ) FROM device_stats
            ),
            'signal_diagnostics_weekly', (
                SELECT jsonb_agg(
                    jsonb_build_object(
                        'day', day_label,
                        'reliable_data_percentage', round(avg_reliability, 0),
                        'error_triggers', error_triggers,
                        'status', CASE 
                                    WHEN avg_reliability >= 98 THEN 'Excellent'
                                    WHEN avg_reliability >= 95 THEN 'Optimal'
                                    ELSE 'Warning'
                                  END
                    )
                ) FROM weekly_stats
            )
        ) INTO result;

    RETURN result;
END;
$function$;