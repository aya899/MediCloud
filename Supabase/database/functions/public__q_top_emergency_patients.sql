-- =============================================================================
-- Function: public.q_top_emergency_patients
-- =============================================================================

CREATE OR REPLACE FUNCTION public.q_top_emergency_patients(p_limit integer DEFAULT 20)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_rows  JSON;
    v_count INT;
BEGIN
    IF NOT public.is_manager() THEN
        RETURN json_build_object(
            'success', FALSE,
            'error',   'unauthorized',
            'message', 'Only Health Analytics Managers can run this query.'
        );
    END IF;

    IF p_limit IS NULL OR p_limit <= 0 OR p_limit > 200 THEN
        p_limit := 20;
    END IF;

    SELECT
        json_agg(row_to_json(t) ORDER BY t.total_alerts DESC, t.last_alert_at DESC),
        COUNT(*)
    INTO v_rows, v_count
    FROM (
        SELECT
            (p.first_name || ' ' || p.last_name)                AS patient_name,
            p.national_id                                       AS national_id,
            COALESCE(h.name, '—')                               AS hospital,
            COALESCE((d.first_name || ' ' || d.last_name), '—') AS doctor,
            COUNT(*) FILTER (WHERE ea.severity = 'critical')    AS critical_alerts,
            COUNT(*) FILTER (WHERE ea.severity = 'warning')     AS warning_alerts,
            COUNT(*)                                            AS total_alerts,
            to_char(MAX(ea.created_at), 'YYYY-MM-DD HH24:MI')   AS last_alert_at
        FROM public.emergency_alerts ea
        JOIN public.patients         p ON p.id = ea.patient_id
        LEFT JOIN public.hospitals   h ON h.hospital_id = p.assigned_hospital_id
        LEFT JOIN public.doctors     d ON d.doctor_id   = p.assigned_doctor_id
        GROUP BY p.id, p.first_name, p.last_name, p.national_id, h.name, d.first_name, d.last_name
        ORDER BY COUNT(*) DESC, MAX(ea.created_at) DESC
        LIMIT p_limit
    ) t;

    RETURN json_build_object(
        'success',      TRUE,
        'query_code',   'top_emergency_patients',
        'query_title',  'Top Patients by Emergency Event Count',
        'generated_at', now(),
        'parameters',   json_build_object('limit', p_limit),
        'columns',      json_build_array(
            json_build_object('key', 'patient_name',    'label', 'Patient Name'),
            json_build_object('key', 'national_id',     'label', 'National ID'),
            json_build_object('key', 'hospital',        'label', 'Hospital'),
            json_build_object('key', 'doctor',          'label', 'Doctor'),
            json_build_object('key', 'critical_alerts', 'label', 'Critical Alerts'),
            json_build_object('key', 'warning_alerts',  'label', 'Warning Alerts'),
            json_build_object('key', 'total_alerts',    'label', 'Total Alerts'),
            json_build_object('key', 'last_alert_at',   'label', 'Last Alert')
        ),
        'rows',         COALESCE(v_rows, '[]'::json),
        'totals',       json_build_object(
            'patient_name',    'Showing',
            'national_id',     NULL,
            'hospital',        NULL,
            'doctor',          NULL,
            'critical_alerts', NULL,
            'warning_alerts',  NULL,
            'total_alerts',    v_count,
            'last_alert_at',   NULL
        )
    );
END;
$function$;