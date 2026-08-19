-- =============================================================================
-- Function: public.q_patients_critical_last_7d
-- =============================================================================

CREATE OR REPLACE FUNCTION public.q_patients_critical_last_7d()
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

    SELECT
        json_agg(row_to_json(t) ORDER BY t.critical_count DESC, t.last_critical_at DESC),
        COUNT(*)
    INTO v_rows, v_count
    FROM (
        SELECT
            (p.first_name || ' ' || p.last_name)                AS patient_name,
            p.national_id                                       AS national_id,
            COALESCE(h.name, '—')                               AS hospital,
            COALESCE((d.first_name || ' ' || d.last_name), '—') AS doctor,
            COUNT(r.id)                                         AS critical_count,
            MAX(r.heart_rate)                                   AS max_hr,
            MIN(r.blood_oxygen)                                 AS min_spo2,
            to_char(MAX(r.created_at), 'YYYY-MM-DD HH24:MI')    AS last_critical_at
        FROM public.heart_health_readings r
        JOIN public.patients          p ON p.id = r.patient_id
        LEFT JOIN public.hospitals    h ON h.hospital_id = p.assigned_hospital_id
        LEFT JOIN public.doctors      d ON d.doctor_id   = p.assigned_doctor_id
        WHERE r.reading_status = 'critical'
          AND r.created_at >= (now() - INTERVAL '7 days')
        GROUP BY p.id, p.first_name, p.last_name, p.national_id, h.name, d.first_name, d.last_name
    ) t;

    RETURN json_build_object(
        'success',      TRUE,
        'query_code',   'patients_critical_last_7d',
        'query_title',  'Patients with Critical Readings — Last 7 Days',
        'generated_at', now(),
        'parameters',   json_build_object(),
        'columns',      json_build_array(
            json_build_object('key', 'patient_name',     'label', 'Patient Name'),
            json_build_object('key', 'national_id',      'label', 'National ID'),
            json_build_object('key', 'hospital',         'label', 'Hospital'),
            json_build_object('key', 'doctor',           'label', 'Doctor'),
            json_build_object('key', 'critical_count',   'label', 'Critical Readings'),
            json_build_object('key', 'max_hr',           'label', 'Max HR'),
            json_build_object('key', 'min_spo2',         'label', 'Min SpO₂'),
            json_build_object('key', 'last_critical_at', 'label', 'Last Critical Event')
        ),
        'rows',         COALESCE(v_rows, '[]'::json),
        'totals',       json_build_object(
            'patient_name',     'Total Patients',
            'national_id',      NULL,
            'hospital',         NULL,
            'doctor',           NULL,
            'critical_count',   v_count,
            'max_hr',           NULL,
            'min_spo2',         NULL,
            'last_critical_at', NULL
        )
    );
END;
$function$;