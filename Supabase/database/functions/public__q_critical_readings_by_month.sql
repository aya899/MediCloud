-- =============================================================================
-- Function: public.q_critical_readings_by_month
-- =============================================================================

CREATE OR REPLACE FUNCTION public.q_critical_readings_by_month(p_from date DEFAULT ((CURRENT_DATE - '6 mons'::interval))::date, p_to date DEFAULT CURRENT_DATE)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_rows         JSON;
    v_total_crit   INT;
    v_total_warn   INT;
    v_total_norm   INT;
    v_total_all    INT;
BEGIN
    IF NOT public.is_manager() THEN
        RETURN json_build_object(
            'success', FALSE,
            'error',   'unauthorized',
            'message', 'Only Health Analytics Managers can run this query.'
        );
    END IF;

    IF p_from > p_to THEN
        RETURN json_build_object(
            'success', FALSE,
            'error',   'invalid_range',
            'message', 'Start date must be before end date.'
        );
    END IF;

    -- Group readings by month + reading_status (using created_at)
    SELECT json_agg(row_to_json(t) ORDER BY t.month_key)
    INTO v_rows
    FROM (
        SELECT
            to_char(date_trunc('month', created_at), 'YYYY-MM')   AS month_key,
            to_char(date_trunc('month', created_at), 'Mon YYYY')  AS month_label,
            COUNT(*) FILTER (WHERE reading_status = 'critical')   AS critical,
            COUNT(*) FILTER (WHERE reading_status = 'warning')    AS warning,
            COUNT(*) FILTER (WHERE reading_status = 'normal')     AS normal,
            COUNT(*)                                               AS total
        FROM public.heart_health_readings
        WHERE created_at >= p_from
          AND created_at <  (p_to + INTERVAL '1 day')
        GROUP BY date_trunc('month', created_at)
    ) t;

    -- Totals across the full range
    SELECT
        COUNT(*) FILTER (WHERE reading_status = 'critical'),
        COUNT(*) FILTER (WHERE reading_status = 'warning'),
        COUNT(*) FILTER (WHERE reading_status = 'normal'),
        COUNT(*)
    INTO v_total_crit, v_total_warn, v_total_norm, v_total_all
    FROM public.heart_health_readings
    WHERE created_at >= p_from
      AND created_at <  (p_to + INTERVAL '1 day');

    RETURN json_build_object(
        'success',      TRUE,
        'query_code',   'critical_readings_by_month',
        'query_title',  'Critical Readings Frequency by Month',
        'generated_at', now(),
        'parameters',   json_build_object('from', p_from, 'to', p_to),
        'columns',      json_build_array(
            json_build_object('key', 'month_label', 'label', 'Month'),
            json_build_object('key', 'critical',    'label', 'Critical'),
            json_build_object('key', 'warning',     'label', 'Warning'),
            json_build_object('key', 'normal',      'label', 'Normal'),
            json_build_object('key', 'total',       'label', 'Total')
        ),
        'rows',         COALESCE(v_rows, '[]'::json),
        'totals',       json_build_object(
            'month_label', 'Total',
            'critical',    v_total_crit,
            'warning',     v_total_warn,
            'normal',      v_total_norm,
            'total',       v_total_all
        )
    );
END;
$function$;