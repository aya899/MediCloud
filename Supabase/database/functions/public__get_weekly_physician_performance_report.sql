-- =============================================================================
-- Function: public.get_weekly_physician_performance_report
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_weekly_physician_performance_report()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    v_snapshot JSON;
    v_activity JSON;
    v_risk JSON;
    v_physician JSON;
    v_report_date TEXT;
BEGIN
    v_report_date := TO_CHAR(NOW(), 'DD-MM-YYYY');

    -- 1. Weekly Snapshot
    v_snapshot := (
        SELECT json_build_object(
            'total_monitored', (SELECT COUNT(*) FROM wearable_devices WHERE status = 'online'),
            'active_doctors', (SELECT COUNT(*) FROM doctors WHERE status = 'active'),
            'critical_events', (SELECT COUNT(*) FROM emergency_alerts WHERE created_at >= NOW() - INTERVAL '7 days'),
            'avg_response_hours', COALESCE((
                SELECT ROUND(AVG(EXTRACT(EPOCH FROM (acknowledged_at - created_at)) / 3600)::numeric, 1)
                FROM emergency_alerts
                WHERE acknowledged_at IS NOT NULL AND created_at >= NOW() - INTERVAL '7 days'
            ), 0.0)
        )
    );

    -- 2. Monitoring Distribution & Engagement
    v_activity := (
        WITH activity_stats AS (
            SELECT 'Wearable Monitoring' as type, (SELECT COUNT(*) FROM heart_health_readings WHERE created_at >= NOW() - INTERVAL '7 days') as count
            UNION ALL
            SELECT 'AI Chatbot Sessions' as type, (SELECT COUNT(*) FROM diagnostic_sessions WHERE trigger_source = 'manual' AND started_at >= NOW() - INTERVAL '7 days') as count
            UNION ALL
            SELECT 'Remote Follow-ups' as type, (SELECT COUNT(*) FROM doctor_patient_access WHERE granted_at >= NOW() - INTERVAL '7 days') as count
        ),
        total_activity AS (
            SELECT SUM(count) as total FROM activity_stats
        )
        SELECT json_agg(json_build_object(
            'type', a.type,
            'count', a.count,
            'pct', CASE WHEN t.total > 0 THEN ROUND((a.count::numeric / t.total) * 100, 1) ELSE 0 END,
            'level', CASE 
                WHEN t.total > 0 AND (a.count::numeric / t.total) > 0.5 THEN 'High'
                WHEN t.total > 0 AND (a.count::numeric / t.total) > 0.2 THEN 'Moderate'
                ELSE 'Stable'
            END
        ))
        FROM activity_stats a, total_activity t
    );

    -- 3. Risk Stratification
    v_risk := (
        WITH risk_counts AS (
            SELECT 
                CASE 
                    WHEN resting_bp_systolic > 160 OR cholesterol_level > 240 THEN 'Critical'
                    WHEN resting_bp_systolic > 140 OR cholesterol_level > 200 THEN 'Moderate'
                    ELSE 'Stable'
                END as risk_level,
                COUNT(*) as patient_count
            FROM patients
            GROUP BY 1
        )
        SELECT json_agg(json_build_object(
            'level', r.risk_level,
            'count', r.patient_count,
            'severity', CASE 
                WHEN r.risk_level = 'Critical' THEN 'Critical'
                WHEN r.risk_level = 'Moderate' THEN 'Warning'
                ELSE 'Normal'
            END
        ))
        FROM risk_counts r
    );

    -- 4. Physician Responsiveness
    v_physician := (
        WITH doctor_stats AS (
            SELECT 
                d.first_name || ' ' || d.last_name as full_name,
                AVG(EXTRACT(EPOCH FROM (ea.acknowledged_at - ea.created_at)) / 60) as avg_min
            FROM doctors d
            LEFT JOIN emergency_alerts ea ON d.doctor_id = ea.acknowledged_by_id
            WHERE d.status = 'active'
            GROUP BY d.doctor_id, d.first_name, d.last_name
        )
        SELECT json_agg(json_build_object(
            'name', s.full_name,
            'time', COALESCE(ROUND(s.avg_min::numeric, 0), 0),
            'status', CASE 
                WHEN s.avg_min < 15 THEN 'Excellent'
                WHEN s.avg_min < 30 THEN 'Target Met'
                ELSE 'Review Required'
            END
        ))
        FROM doctor_stats s
    );

    RETURN json_build_object(
        'snapshot', v_snapshot,
        'activity', COALESCE(v_activity, '[]'::json),
        'risk', COALESCE(v_risk, '[]'::json),
        'physician', COALESCE(v_physician, '[]'::json),
        'report_date', v_report_date
    );
END;
$function$;