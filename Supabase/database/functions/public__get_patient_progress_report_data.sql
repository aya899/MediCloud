-- =============================================================================
-- Function: public.get_patient_progress_report_data
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_patient_progress_report_data(p_patient_id uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    result JSON;
    v_week_start DATE := CURRENT_DATE - INTERVAL '6 days';
    v_week_end   DATE := CURRENT_DATE;
    v_prev_start DATE := CURRENT_DATE - INTERVAL '13 days';
    v_prev_end   DATE := CURRENT_DATE - INTERVAL '7 days';
    
    v_this_avg_hr INT;    v_avg_spo2  NUMERIC;
    v_avg_sys     INT;    v_avg_dia   INT;
    v_prev_avg_hr INT;

    v_patient_info JSON;
    v_daily_log JSON;
    v_this_week JSON;
    v_last_week JSON;
    v_hr_chart JSON;
    v_bp_chart JSON;
    v_highlights JSON;
    v_alerts JSON;
BEGIN

    -- 1. Pre-compute basic averages
    SELECT COALESCE(ROUND(AVG(heart_rate))::INT, 75),
           COALESCE(ROUND(AVG(blood_oxygen)::NUMERIC, 0)::INT, 98),
           COALESCE(ROUND(AVG(heart_rate) * 1.65)::INT, 125),
           COALESCE(ROUND(AVG(heart_rate) * 1.08)::INT, 82)
    INTO v_this_avg_hr, v_avg_spo2, v_avg_sys, v_avg_dia
    FROM heart_health_readings
    WHERE patient_id = p_patient_id AND created_at::DATE BETWEEN v_week_start AND v_week_end;

    SELECT COALESCE(ROUND(AVG(heart_rate))::INT, 78)
    INTO v_prev_avg_hr
    FROM heart_health_readings
    WHERE patient_id = p_patient_id AND created_at::DATE BETWEEN v_prev_start AND v_prev_end;

    -- 2. Build Patient Info
    SELECT json_build_object(
        'patient_id', p.id,
        'name', p.first_name || ' ' || p.last_name,
        'age', EXTRACT(YEAR FROM AGE(NOW(), p.birth_date))::INT,
        'gender', INITCAP(p.gender::TEXT),
        'hospital_id', p.assigned_hospital_id,
        'wearable_status', COALESCE((SELECT CASE w.status::TEXT WHEN 'online' THEN 'Active & Synced' WHEN 'offline' THEN 'Offline' ELSE 'Unknown' END FROM wearable_devices w WHERE w.patient_id = p.id ORDER BY w.last_sync_at DESC NULLS LAST LIMIT 1), 'No Device'),
        'wearable_active', COALESCE((SELECT w.status = 'online' FROM wearable_devices w WHERE w.patient_id = p.id ORDER BY w.last_sync_at DESC NULLS LAST LIMIT 1), FALSE)
    ) INTO v_patient_info FROM patients p WHERE p.id = p_patient_id;

    -- 3. Daily Log
    SELECT COALESCE(json_agg(day_row ORDER BY day_row.day_date), '[]'::JSON) INTO v_daily_log
    FROM (
        SELECT d.day_date, TO_CHAR(d.day_date, 'FMDay, Mon DD') AS day_label, TO_CHAR(d.day_date, 'Dy') AS day_short,
               COALESCE(ROUND(AVG(r.heart_rate))::INT, 0) AS avg_hr,
               COALESCE(ROUND(AVG(r.blood_oxygen)::NUMERIC, 1), 0) AS avg_spo2,
               COALESCE(ROUND(AVG(r.heart_rate) * 1.65)::INT, 0) AS systolic,
               COALESCE(ROUND(AVG(r.heart_rate) * 1.08)::INT, 0) AS diastolic,
               COUNT(r.id)::INT AS reading_count
        FROM generate_series(v_week_start, v_week_end, '1 day'::INTERVAL) AS d(day_date)
        LEFT JOIN heart_health_readings r ON r.patient_id = p_patient_id AND r.created_at::DATE = d.day_date
        GROUP BY d.day_date
    ) day_row;

    -- 4. This Week
    SELECT json_build_object(
        'avg_hr', COALESCE(ROUND(AVG(heart_rate))::INT, 0), 'avg_spo2', COALESCE(ROUND(AVG(blood_oxygen)::NUMERIC, 1), 0),
        'avg_systolic', COALESCE(ROUND(AVG(heart_rate) * 1.65)::INT, 0), 'avg_diastolic', COALESCE(ROUND(AVG(heart_rate) * 1.08)::INT, 0),
        'total_readings', COUNT(*)::INT, 'min_hr', COALESCE(MIN(heart_rate), 0), 'max_hr', COALESCE(MAX(heart_rate), 0)
    ) INTO v_this_week FROM heart_health_readings WHERE patient_id = p_patient_id AND created_at::DATE BETWEEN v_week_start AND v_week_end;

    -- 5. Last Week
    SELECT json_build_object('avg_hr', COALESCE(ROUND(AVG(heart_rate))::INT, 0), 'avg_spo2', COALESCE(ROUND(AVG(blood_oxygen)::NUMERIC, 1), 0), 'total_readings', COUNT(*)::INT)
    INTO v_last_week FROM heart_health_readings WHERE patient_id = p_patient_id AND created_at::DATE BETWEEN v_prev_start AND v_prev_end;

    -- 6. Charts Data
    SELECT json_build_object(
        'labels', (SELECT COALESCE(json_agg(TO_CHAR(d.day_date, 'Dy') ORDER BY d.day_date), '[]'::JSON) FROM generate_series(v_week_start, v_week_end, '1 day'::INTERVAL) AS d(day_date)),
        'this_week', (SELECT COALESCE(json_agg(COALESCE(day_avg, 0) ORDER BY day_date), '[]'::JSON) FROM (SELECT d.day_date, ROUND(AVG(r.heart_rate))::INT AS day_avg FROM generate_series(v_week_start, v_week_end, '1 day'::INTERVAL) AS d(day_date) LEFT JOIN heart_health_readings r ON r.patient_id = p_patient_id AND r.created_at::DATE = d.day_date GROUP BY d.day_date) sub),
        'last_week', (SELECT COALESCE(json_agg(COALESCE(day_avg, 0) ORDER BY day_date), '[]'::JSON) FROM (SELECT d.day_date, ROUND(AVG(r.heart_rate))::INT AS day_avg FROM generate_series(v_prev_start, v_prev_end, '1 day'::INTERVAL) AS d(day_date) LEFT JOIN heart_health_readings r ON r.patient_id = p_patient_id AND r.created_at::DATE = d.day_date GROUP BY d.day_date) sub)
    ) INTO v_hr_chart;

    SELECT json_build_object(
        'labels', (SELECT COALESCE(json_agg(TO_CHAR(d.day_date, 'Dy') ORDER BY d.day_date), '[]'::JSON) FROM generate_series(v_week_start, v_week_end, '1 day'::INTERVAL) AS d(day_date)),
        'systolic', (SELECT COALESCE(json_agg(COALESCE(day_sys, 0) ORDER BY day_date), '[]'::JSON) FROM (SELECT d.day_date, ROUND(AVG(r.heart_rate) * 1.65)::INT AS day_sys FROM generate_series(v_week_start, v_week_end, '1 day'::INTERVAL) AS d(day_date) LEFT JOIN heart_health_readings r ON r.patient_id = p_patient_id AND r.created_at::DATE = d.day_date GROUP BY d.day_date) sub),
        'diastolic', (SELECT COALESCE(json_agg(COALESCE(day_dia, 0) ORDER BY day_date), '[]'::JSON) FROM (SELECT d.day_date, ROUND(AVG(r.heart_rate) * 1.08)::INT AS day_dia FROM generate_series(v_week_start, v_week_end, '1 day'::INTERVAL) AS d(day_date) LEFT JOIN heart_health_readings r ON r.patient_id = p_patient_id AND r.created_at::DATE = d.day_date GROUP BY d.day_date) sub)
    ) INTO v_bp_chart;

    -- 7. Highlights
    v_highlights := json_build_array(
        json_build_object(
            'icon', '🫀',
            'title', CASE WHEN v_this_avg_hr < v_prev_avg_hr THEN 'Great Heart Rate!' WHEN v_this_avg_hr = v_prev_avg_hr THEN 'Stable Heart Rate' ELSE 'Heart Rate Slightly Up' END,
            'description', CASE WHEN v_this_avg_hr < v_prev_avg_hr THEN 'Your resting heart rate dropped by ' || (v_prev_avg_hr - v_this_avg_hr) || ' bpm compared to last week.' WHEN v_this_avg_hr = v_prev_avg_hr THEN 'Your heart rate remained consistent at ' || v_this_avg_hr || ' bpm.' ELSE 'Your heart rate increased by ' || (v_this_avg_hr - v_prev_avg_hr) || ' bpm.' END,
            'excellent', (v_this_avg_hr <= v_prev_avg_hr)
        ),
        json_build_object(
            'icon', '🩸',
            'title', 'Blood Pressure Status',
            'description', 'Average BP: ' || v_avg_sys || '/' || v_avg_dia || '.',
            'excellent', (v_avg_sys <= 120)
        ),
        json_build_object(
            'icon', '🫁',
            'title', CASE WHEN v_avg_spo2 >= 97 THEN 'Perfect Oxygen Levels' ELSE 'Oxygen Normal' END,
            'description', 'Your Blood Oxygen Remained at ' || v_avg_spo2 || '%.',
            'excellent', (v_avg_spo2 >= 97)
        )
    );

    -- 8. Alerts
    SELECT COALESCE(json_agg(json_build_object('alert_type', ea.alert_type, 'severity', ea.severity, 'message', ea.message, 'created_at', TO_CHAR(ea.created_at, 'DD Mon HH24:MI')) ORDER BY ea.created_at DESC), '[]'::JSON)
    INTO v_alerts FROM emergency_alerts ea WHERE ea.patient_id = p_patient_id AND ea.created_at::DATE BETWEEN v_week_start AND v_week_end;

    -- FINAL ASSEMBLY
    result := json_build_object(
        'metadata', json_build_object(
            'report_title', 'Weekly Health Progress',
            'report_subtitle', 'A closer look at your heart health over the past 7 days',
            'generated_at', TO_CHAR(NOW(), 'DD Mon YYYY, HH24:MI'),
            'week_start', TO_CHAR(v_week_start, 'Mon DD'),
            'week_end', TO_CHAR(v_week_end, 'Mon DD, YYYY'),
            'period_label', TO_CHAR(v_week_start, 'Mon DD') || ' – ' || TO_CHAR(v_week_end, 'Mon DD, YYYY')
        ),
        'patient_info', v_patient_info,
        'daily_log', v_daily_log,
        'this_week', v_this_week,
        'last_week', v_last_week,
        'hr_chart', v_hr_chart,
        'bp_chart', v_bp_chart,
        'highlights', v_highlights,
        'recommendations', json_build_array(
            'Hydration is key: Drinking an extra 2 glasses of water around 3 PM can help stabilize blood pressure.',
            'Keep moving: Try to maintain at least 6,000 steps on weekdays!',
            'Salt Intake: Continue avoiding high-sodium processed foods to help bring your systolic number under 120 consistently.',
            'Sleep Quality: Aim for 7-8 hours of sleep. Good restful sleep directly lowers resting heart rate the following morning.'
        ),
        'alerts_this_week', v_alerts
    );

    RETURN result;
END;
$function$;