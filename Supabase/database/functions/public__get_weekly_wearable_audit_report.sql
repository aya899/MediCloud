-- =============================================================================
-- Function: public.get_weekly_wearable_audit_report
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_weekly_wearable_audit_report()
 RETURNS json
 LANGUAGE sql
 STABLE
AS $function$
WITH device_health_distribution AS (
    SELECT 
        CASE 
            WHEN status::text = 'online' THEN 'Stable (Online)'
            WHEN status::text = 'offline' THEN 'Offline / Repair'
            WHEN status::text = 'low_battery' THEN 'Low Battery'
            WHEN status::text = 'malfunction' THEN 'Malfunctioning'
            ELSE 'Unknown'
        END AS device_status,
        COUNT(*) as device_count,
        ROUND(
            COUNT(*) * 100.0 / NULLIF((SELECT COUNT(*) FROM wearable_devices), 0),
            1
        ) as percentage,
        CASE 
            WHEN status::text = 'online' THEN 'No action required, continue background monitoring.'
            WHEN status::text = 'low_battery' THEN 'Send an automated App notification to the patient to charge the device.'
            WHEN status::text = 'malfunction' THEN 'Send an automated App notification to the patient.'
            WHEN status::text = 'offline' THEN 'Flag as "Inactive" in the patient screen until recalibration is complete.'
            ELSE 'Review status'
        END AS maintenance_action,
        CASE 
            WHEN status::text = 'online' THEN '#4CAF50'
            WHEN status::text = 'low_battery' THEN '#FFA726'
            WHEN status::text = 'malfunction' THEN '#F44336'
            WHEN status::text = 'offline' THEN '#9C27B0'
            ELSE '#757575'
        END AS color
    FROM wearable_devices
    GROUP BY status::text
),
weekly_data_integrity AS (
    SELECT 
        TO_CHAR(DATE_TRUNC('day', created_at), 'Day') AS day_of_week,
        ROUND(
            COUNT(*) FILTER (WHERE data_quality_notes IS NULL OR data_quality_notes ~ '^(normal|optimal)') * 100.0 / 
            NULLIF(COUNT(*), 0),
            0
        )::int AS reliable_data_percentage,
        COUNT(*) FILTER (WHERE data_quality_notes ~ '(error|warning|critical)') as error_triggers,
        CASE 
            WHEN COUNT(*) FILTER (WHERE data_quality_notes ~ '(error|warning|critical)') <= 1 THEN 'Excellent'
            WHEN COUNT(*) FILTER (WHERE data_quality_notes ~ '(error|warning|critical)') <= 2 THEN 'Optimal'
            WHEN COUNT(*) FILTER (WHERE data_quality_notes ~ '(error|warning|critical)') <= 3 THEN 'Warning'
            ELSE 'Review'
        END AS signal_quality_status,
        EXTRACT(DOW FROM DATE_TRUNC('day', created_at))::int AS day_order
    FROM heart_health_readings
    WHERE created_at >= CURRENT_DATE - INTERVAL '7 days'
    GROUP BY DATE_TRUNC('day', created_at)
    ORDER BY day_order
),
device_connectivity_trend AS (
    SELECT 
        last_sync_at,
        status::text,
        COUNT(*) as sync_count
    FROM wearable_devices
    GROUP BY last_sync_at, status::text
),
overall_fleet_statistics AS (
    SELECT 
        (SELECT COUNT(*) FROM wearable_devices WHERE status::text = 'online') as online_devices,
        (SELECT COUNT(*) FROM wearable_devices WHERE status::text = 'offline') as offline_devices,
        (SELECT COUNT(*) FROM wearable_devices WHERE status::text = 'low_battery') as low_battery_devices,
        (SELECT COUNT(*) FROM wearable_devices WHERE status::text = 'malfunction') as malfunctioning_devices,
        COUNT(*) as total_devices
    FROM wearable_devices
)
SELECT json_build_object(
    'metadata', json_build_object(
        'reportType', 'Weekly Wearable Audit',
        'reportTitle', 'Weekly Wearable Connectivity & Data Integrity Audit',
        'reportPeriod', 'Weekly',
        'generatedAt', TO_CHAR(NOW(), 'MM/DD/YYYY'),
        'reportDate', TO_CHAR(CURRENT_DATE, 'YYYY-MM-DD'),
        'version', '1.0'
    ),
    'wearableFleetHealth', json_build_object(
        'sectionTitle', 'Wearable Fleet Health & Connectivity Audit',
        'figureTitle', 'Real-time Operational Status',
        'figureType', 'donut_chart',
        'totalDevices', (SELECT total_devices FROM overall_fleet_statistics),
        'summary', json_build_object(
            'onlinePercentage', (SELECT ROUND(online_devices * 100.0 / total_devices, 1) FROM overall_fleet_statistics),
            'offlinePercentage', (SELECT ROUND(offline_devices * 100.0 / total_devices, 1) FROM overall_fleet_statistics),
            'lowBatteryPercentage', (SELECT ROUND(low_battery_devices * 100.0 / total_devices, 1) FROM overall_fleet_statistics),
            'malfunctioningPercentage', (SELECT ROUND(malfunctioning_devices * 100.0 / total_devices, 1) FROM overall_fleet_statistics)
        ),
        'data', (
            SELECT json_agg(
                json_build_object(
                    'deviceStatus', device_status,
                    'percentage', percentage,
                    'maintenanceAction', maintenance_action,
                    'color', color,
                    'deviceCount', device_count
                ) ORDER BY percentage DESC
            )
            FROM device_health_distribution
        )
    ),
    'weeklyDataIntegrity', json_build_object(
        'sectionTitle', 'Weekly Data Integrity & Error Detection Rate',
        'figureTitle', 'Signal Reliability and Error Logs',
        'figureType', 'combo_chart',
        'data', (
            SELECT json_agg(
                json_build_object(
                    'dayOfWeek', REPLACE(day_of_week, ' ', ''),
                    'reliableDataPercentage', reliable_data_percentage,
                    'errorTriggers', error_triggers,
                    'signalQualityStatus', signal_quality_status,
                    'color', CASE 
                        WHEN signal_quality_status = 'Excellent' THEN '#4CAF50'
                        WHEN signal_quality_status = 'Optimal' THEN '#8BC34A'
                        WHEN signal_quality_status = 'Warning' THEN '#FFC107'
                        ELSE '#FF9800'
                    END
                ) ORDER BY day_order
            )
            FROM weekly_data_integrity
        )
    ),
    'deviceConnectivityTrend', json_build_object(
        'sectionTitle', 'Device Connectivity Trend',
        'totalSyncEvents', (SELECT SUM(sync_count) FROM device_connectivity_trend),
        'recentSyncTime', (SELECT MAX(last_sync_at) FROM wearable_devices)
    ),
    'statistics', json_build_object(
        'totalDevices', (SELECT total_devices FROM overall_fleet_statistics),
        'onlineDevices', (SELECT online_devices FROM overall_fleet_statistics),
        'offlineDevices', (SELECT offline_devices FROM overall_fleet_statistics),
        'lowBatteryDevices', (SELECT low_battery_devices FROM overall_fleet_statistics),
        'malfunctioningDevices', (SELECT malfunctioning_devices FROM overall_fleet_statistics),
        'fleetHealthPercentage', (SELECT ROUND(online_devices * 100.0 / total_devices, 1) FROM overall_fleet_statistics),
        'averageDataReliability', (
            SELECT ROUND(AVG(reliable_data_percentage), 1) 
            FROM weekly_data_integrity
        )
    ),
    'recommendations', json_build_object(
        'immediateActions', (
            SELECT json_agg(
                json_build_object(
                    'priority', 'High',
                    'action', maintenance_action,
                    'affectedDevices', device_count,
                    'deviceStatus', device_status
                )
            )
            FROM device_health_distribution
            WHERE device_status IN ('Low Battery', 'Malfunctioning', 'Offline / Repair')
        ),
        'weeklyObservations', (
            SELECT json_agg(
                json_build_object(
                    'day', day_of_week,
                    'status', signal_quality_status,
                    'recommendation', CASE 
                        WHEN signal_quality_status = 'Review' THEN 'Requires manual review and investigation'
                        WHEN signal_quality_status = 'Warning' THEN 'Monitor closely for improvements'
                        WHEN signal_quality_status = 'Optimal' THEN 'Continue current monitoring protocol'
                        ELSE 'No action needed, maintain current settings'
                    END
                )
            )
            FROM weekly_data_integrity
            WHERE signal_quality_status IN ('Warning', 'Review')
        )
    ),
    'auditSignature', json_build_object(
        'signature', '----------',
        'reportGenerated', TO_CHAR(NOW(), 'MM/DD/YYYY'),
        'approvalStamp', 'MediCloud Audit Report'
    )
);
$function$;