-- =============================================================================
-- Function: public.get_readings_for_chart
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_readings_for_chart(p_period text DEFAULT 'day'::text, p_date date DEFAULT CURRENT_DATE)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_patient_id UUID;
    v_start TIMESTAMPTZ;
    v_end TIMESTAMPTZ;
    v_label TEXT;
BEGIN
    v_patient_id := auth.uid();

    -- CALCULATE DATE RANGE
    CASE p_period
        WHEN 'day' THEN
            v_start := p_date::timestamptz;
            v_end := (p_date + interval '1 day')::timestamptz;
            v_label := to_char(p_date, 'Mon DD');
        WHEN 'week' THEN
            v_start := date_trunc('week', p_date::timestamptz);
            v_end := v_start + interval '7 days';
            v_label := to_char(v_start, 'Mon DD') || ' - ' || to_char((v_end - interval '1 day'), 'Mon DD');
        WHEN 'month' THEN
            v_start := date_trunc('month', p_date::timestamptz);
            v_end := v_start + interval '1 month';
            v_label := to_char(v_start, 'Mon YYYY');
        WHEN '3months' THEN
            v_start := date_trunc('month', p_date::timestamptz) - interval '2 months';
            v_end := date_trunc('month', p_date::timestamptz) + interval '1 month';
            v_label := to_char(v_start, 'Mon') || ' - ' || to_char((v_end - interval '1 day'), 'Mon YYYY');
        ELSE
            v_start := p_date::timestamptz;
            v_end := (p_date + interval '1 day')::timestamptz;
            v_label := to_char(p_date, 'Mon DD');
    END CASE;

    -- RETURN COMPLETE CHART DATA
    RETURN json_build_object(
        'success', true,
        'period', p_period,
        'date_label', v_label,
        'start_date', v_start,
        'end_date', v_end,

        -- CHART POINTS (aggregated buckets)
        'chart', CASE p_period

            -- DAY VIEW: hourly buckets (00-23)
            WHEN 'day' THEN (
                SELECT COALESCE(json_agg(point ORDER BY point->>'hour'), '[]'::json)
                FROM (
                    SELECT json_build_object(
                        'hour', to_char(h, 'HH24'),
                        'hour_label', to_char(h, 'HH24'),
                        'avg_hr', COALESCE(round(avg(r.heart_rate)::numeric, 1), 0),
                        'avg_oxygen', COALESCE(round(avg(r.blood_oxygen)::numeric, 1), 0),
                        'max_hr', COALESCE(max(r.heart_rate), 0),
                        'min_hr', COALESCE(min(r.heart_rate), 0),
                        'readings_count', count(r.id)::int
                    ) AS point
                    FROM generate_series(v_start, v_end - interval '1 hour', interval '1 hour') AS h
                    LEFT JOIN heart_health_readings r
                        ON r.patient_id = v_patient_id
                        AND r.created_at >= h
                        AND r.created_at < h + interval '1 hour'
                    GROUP BY h
                ) hourly
            )

            -- WEEK VIEW: daily buckets (Sun-Sat)
            WHEN 'week' THEN (
                SELECT COALESCE(json_agg(point ORDER BY point->>'date'), '[]'::json)
                FROM (
                    SELECT json_build_object(
                        'date', d::date,
                        'day_name', to_char(d, 'Dy'),
                        'avg_hr', COALESCE(round(avg(r.heart_rate)::numeric, 1), 0),
                        'avg_oxygen', COALESCE(round(avg(r.blood_oxygen)::numeric, 1), 0),
                        'max_hr', COALESCE(max(r.heart_rate), 0),
                        'min_hr', COALESCE(min(r.heart_rate), 0),
                        'readings_count', count(r.id)::int
                    ) AS point
                    FROM generate_series(v_start, v_end - interval '1 day', interval '1 day') AS d
                    LEFT JOIN heart_health_readings r
                        ON r.patient_id = v_patient_id
                        AND r.created_at >= d
                        AND r.created_at < d + interval '1 day'
                    GROUP BY d
                ) daily
            )

            -- MONTH VIEW: daily buckets (1-30/31)
            WHEN 'month' THEN (
                SELECT COALESCE(json_agg(point ORDER BY point->>'date'), '[]'::json)
                FROM (
                    SELECT json_build_object(
                        'date', d::date,
                        'day_num', EXTRACT(DAY FROM d)::int,
                        'avg_hr', COALESCE(round(avg(r.heart_rate)::numeric, 1), 0),
                        'avg_oxygen', COALESCE(round(avg(r.blood_oxygen)::numeric, 1), 0),
                        'max_hr', COALESCE(max(r.heart_rate), 0),
                        'min_hr', COALESCE(min(r.heart_rate), 0),
                        'readings_count', count(r.id)::int
                    ) AS point
                    FROM generate_series(v_start, v_end - interval '1 day', interval '1 day') AS d
                    LEFT JOIN heart_health_readings r
                        ON r.patient_id = v_patient_id
                        AND r.created_at >= d
                        AND r.created_at < d + interval '1 day'
                    GROUP BY d
                ) daily
            )

            -- 3 MONTHS VIEW: weekly buckets
            WHEN '3months' THEN (
                SELECT COALESCE(json_agg(point ORDER BY point->>'week_start'), '[]'::json)
                FROM (
                    SELECT json_build_object(
                        'week_start', w::date,
                        'week_label', to_char(w, 'Mon DD'),
                        'avg_hr', COALESCE(round(avg(r.heart_rate)::numeric, 1), 0),
                        'avg_oxygen', COALESCE(round(avg(r.blood_oxygen)::numeric, 1), 0),
                        'max_hr', COALESCE(max(r.heart_rate), 0),
                        'min_hr', COALESCE(min(r.heart_rate), 0),
                        'readings_count', count(r.id)::int
                    ) AS point
                    FROM generate_series(v_start, v_end - interval '1 week', interval '1 week') AS w
                    LEFT JOIN heart_health_readings r
                        ON r.patient_id = v_patient_id
                        AND r.created_at >= w
                        AND r.created_at < w + interval '1 week'
                    GROUP BY w
                ) weekly
            )

            ELSE '[]'::json
        END,
        -- (bottom cards)
        'stats', (
            SELECT json_build_object(
                'avg_hr', COALESCE(round(avg(heart_rate)::numeric, 1), 0),
                'min_hr', COALESCE(min(heart_rate), 0),
                'max_hr', COALESCE(max(heart_rate), 0),
                'avg_oxygen', COALESCE(round(avg(blood_oxygen)::numeric, 1), 0),
                'min_oxygen', COALESCE(round(min(blood_oxygen)::numeric, 1), 0),
                'max_oxygen', COALESCE(round(max(blood_oxygen)::numeric, 1), 0),
                'total_readings', count(*)::int,
                'critical_count', count(*) FILTER (WHERE reading_status = 'critical')::int,
                'warning_count', count(*) FILTER (WHERE reading_status = 'warning')::int,
                'normal_count', count(*) FILTER (WHERE reading_status = 'normal')::int
            )
            FROM heart_health_readings
            WHERE patient_id = v_patient_id
              AND created_at >= v_start
              AND created_at < v_end
        ),

    -- (< > arrows)
        'has_previous', EXISTS (
            SELECT 1 FROM heart_health_readings
            WHERE patient_id = v_patient_id
              AND created_at < v_start
            LIMIT 1
        ),
        'has_next', (v_end <= now()),

        'previous_date', CASE p_period
            WHEN 'day' THEN (p_date - interval '1 day')::date
            WHEN 'week' THEN (p_date - interval '7 days')::date
            WHEN 'month' THEN (p_date - interval '1 month')::date
            WHEN '3months' THEN (p_date - interval '3 months')::date
        END,
        'next_date', CASE p_period
            WHEN 'day' THEN (p_date + interval '1 day')::date
            WHEN 'week' THEN (p_date + interval '7 days')::date
            WHEN 'month' THEN (p_date + interval '1 month')::date
            WHEN '3months' THEN (p_date + interval '3 months')::date
        END
    );
END;
$function$;