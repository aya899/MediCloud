-- =============================================================================
-- Function: public.q_wearable_adoption
-- =============================================================================

CREATE OR REPLACE FUNCTION public.q_wearable_adoption()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_total_patients      INT;
    v_patients_with_dev   INT;
    v_online              INT;
    v_offline             INT;
    v_malfunction         INT;
    v_adoption_rate       NUMERIC;
    v_rows                JSON;
BEGIN
    IF NOT public.is_manager() THEN
        RETURN json_build_object(
            'success', FALSE,
            'error',   'unauthorized',
            'message', 'Only Health Analytics Managers can run this query.'
        );
    END IF;

    -- Total patients (count all rows in patients table)
    SELECT COUNT(*) INTO v_total_patients FROM public.patients;

    -- Patients who have at least one device
    SELECT COUNT(DISTINCT patient_id) INTO v_patients_with_dev
    FROM public.wearable_devices
    WHERE patient_id IS NOT NULL;

    -- Devices grouped by status
    SELECT
        COUNT(*) FILTER (WHERE status = 'online'),
        COUNT(*) FILTER (WHERE status = 'offline'),
        COUNT(*) FILTER (WHERE status = 'malfunction')
    INTO v_online, v_offline, v_malfunction
    FROM public.wearable_devices;

    v_adoption_rate := CASE WHEN v_total_patients = 0 THEN 0
                            ELSE ROUND((v_patients_with_dev::numeric / v_total_patients) * 100, 1)
                       END;

    v_rows := json_build_array(
        json_build_object('metric', 'Total Registered Patients',     'value', v_total_patients),
        json_build_object('metric', 'Patients with Wearable Device', 'value', v_patients_with_dev),
        json_build_object('metric', 'Adoption Rate (%)',             'value', v_adoption_rate),
        json_build_object('metric', 'Devices Online',                'value', v_online),
        json_build_object('metric', 'Devices Offline',               'value', v_offline),
        json_build_object('metric', 'Devices in Malfunction',        'value', v_malfunction)
    );

    RETURN json_build_object(
        'success',      TRUE,
        'query_code',   'wearable_adoption',
        'query_title',  'Wearable Device Adoption Rate',
        'generated_at', now(),
        'parameters',   json_build_object(),
        'columns',      json_build_array(
            json_build_object('key', 'metric', 'label', 'Metric'),
            json_build_object('key', 'value',  'label', 'Value')
        ),
        'rows',         v_rows,
        'totals',       NULL
    );
END;
$function$;