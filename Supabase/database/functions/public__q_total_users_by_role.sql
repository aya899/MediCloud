-- =============================================================================
-- Function: public.q_total_users_by_role
-- =============================================================================

CREATE OR REPLACE FUNCTION public.q_total_users_by_role()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_rows  JSON;
    v_total INT;
BEGIN
    IF NOT public.is_manager() THEN
        RETURN json_build_object(
            'success', FALSE,
            'error',   'unauthorized',
            'message', 'Only Health Analytics Managers can run this query.'
        );
    END IF;

    -- Total users (excluding Manager role itself)
    SELECT COUNT(*) INTO v_total
    FROM public.profiles
    WHERE role IN ('Patient', 'Doctor', 'Hospital');

    -- Group by role with percentages
    SELECT json_agg(row_to_json(t))
    INTO v_rows
    FROM (
        SELECT
            p.role::text AS role,
            COUNT(*)     AS count,
            CASE WHEN v_total = 0 THEN 0
                 ELSE ROUND((COUNT(*)::numeric / v_total) * 100, 1)
            END          AS percentage
        FROM public.profiles p
        WHERE p.role IN ('Patient', 'Doctor', 'Hospital')
        GROUP BY p.role
        ORDER BY count DESC
    ) t;

    RETURN json_build_object(
        'success',      TRUE,
        'query_code',   'total_users_by_role',
        'query_title',  'Total Users by Role — Platform Wide',
        'generated_at', now(),
        'parameters',   json_build_object(),
        'columns',      json_build_array(
            json_build_object('key', 'role',       'label', 'Role'),
            json_build_object('key', 'count',      'label', 'Count'),
            json_build_object('key', 'percentage', 'label', 'Percentage (%)')
        ),
        'rows',         COALESCE(v_rows, '[]'::json),
        'totals',       json_build_object(
            'role',       'Total',
            'count',      v_total,
            'percentage', 100.0
        )
    );
END;
$function$;