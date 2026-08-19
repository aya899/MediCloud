-- =============================================================================
-- Function: public.get_my_visit_history
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_my_visit_history(p_limit integer DEFAULT 20, p_offset integer DEFAULT 0)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_patient_id UUID;
    v_visits JSON;
    v_total INT;
BEGIN
    v_patient_id := auth.uid();
    IF v_patient_id IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Authentication required');
    END IF;

    -- Get total count
    SELECT COUNT(*) INTO v_total
    FROM hospital_visits
    WHERE patient_id = v_patient_id;

    -- Get visits with hospital + doctor info
    SELECT COALESCE(json_agg(
        json_build_object(
            'visit_id', hv.visit_id,
            'status', hv.status,
            'discharge_summary', hv.discharge_summary,
            'created_at', hv.created_at,
            'updated_at', hv.updated_at,
            'hospital', json_build_object(
                'hospital_id', h.hospital_id,
                'name', h.name,
                'city', h.city
            ),
            'doctor', json_build_object(
                'first_name', d.first_name,
                'last_name', d.last_name
            )
        ) ORDER BY hv.created_at DESC
    ), '[]'::json) INTO v_visits
    FROM hospital_visits hv
    JOIN hospitals h ON h.hospital_id = hv.hospital_id
    LEFT JOIN doctors d ON d.doctor_id = hv.doctor_id
    WHERE hv.patient_id = v_patient_id
    ORDER BY hv.created_at DESC
    LIMIT p_limit OFFSET p_offset;

    RETURN json_build_object(
        'success', true,
        'total', v_total,
        'visits', v_visits
    );
END;
$function$;