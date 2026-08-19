-- =============================================================================
-- Function: public.get_hospital_active_visits
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_hospital_active_visits()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_hospital_id TEXT;
    v_incoming JSON;
    v_in_er JSON;
    v_recovery JSON;
    v_count_incoming INT;
    v_count_in_er INT;
    v_count_recovery INT;
BEGIN
    -- Hospital auth pattern
    SELECT hospital_id INTO v_hospital_id
    FROM hospitals WHERE auth_id = auth.uid();

    IF v_hospital_id IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Hospital not found for authenticated user');
    END IF;

    -- INCOMING: ambulance phases (not yet at ER)
    SELECT COALESCE(json_agg(
        json_build_object(
            'visit_id', hv.visit_id,
            'status', hv.status,
            'created_at', hv.created_at,
            'patient', json_build_object(
                'first_name', p.first_name,
                'last_name', p.last_name,
                'phone_number', p.phone_number
            ),
            'doctor', json_build_object(
                'first_name', d.first_name,
                'last_name', d.last_name
            ),
            'ambulance', json_build_object(
                'dispatch_id', ad.dispatch_id,
                'current_lat', ad.current_lat,
                'current_lng', ad.current_lng,
                'eta_minutes', ad.eta_minutes,
                'phase', ad.phase
            )
        ) ORDER BY hv.created_at ASC
    ), '[]'::json) INTO v_incoming
    FROM hospital_visits hv
    JOIN patients p ON p.id = hv.patient_id
    LEFT JOIN doctors d ON d.doctor_id = hv.doctor_id
    LEFT JOIN ambulance_dispatches ad ON ad.visit_id = hv.visit_id
    WHERE hv.hospital_id = v_hospital_id
      AND hv.status IN ('ambulance_dispatched', 'ambulance_en_route',
                         'ambulance_arrived_patient', 'transporting_to_hospital');

    -- IN ER: patient has arrived, being treated
    SELECT COALESCE(json_agg(
        json_build_object(
            'visit_id', hv.visit_id,
            'status', hv.status,
            'created_at', hv.created_at,
            'updated_at', hv.updated_at,
            'patient', json_build_object(
                'patient_id', p.id,
                'first_name', p.first_name,
                'last_name', p.last_name,
                'phone_number', p.phone_number,
                'blood_type', p.blood_type
            ),
            'doctor', json_build_object(
                'first_name', d.first_name,
                'last_name', d.last_name
            )
        ) ORDER BY hv.updated_at ASC
    ), '[]'::json) INTO v_in_er
    FROM hospital_visits hv
    JOIN patients p ON p.id = hv.patient_id
    LEFT JOIN doctors d ON d.doctor_id = hv.doctor_id
    WHERE hv.hospital_id = v_hospital_id
      AND hv.status IN ('arrived_at_er', 'triage', 'under_examination',
                         'treatment_in_progress', 'under_observation');

    -- RECOVERY: ready for discharge decisions
    SELECT COALESCE(json_agg(
        json_build_object(
            'visit_id', hv.visit_id,
            'status', hv.status,
            'created_at', hv.created_at,
            'updated_at', hv.updated_at,
            'patient', json_build_object(
                'patient_id', p.id,
                'first_name', p.first_name,
                'last_name', p.last_name
            ),
            'doctor', json_build_object(
                'first_name', d.first_name,
                'last_name', d.last_name
            )
        ) ORDER BY hv.updated_at ASC
    ), '[]'::json) INTO v_recovery
    FROM hospital_visits hv
    JOIN patients p ON p.id = hv.patient_id
    LEFT JOIN doctors d ON d.doctor_id = hv.doctor_id
    WHERE hv.hospital_id = v_hospital_id
      AND hv.status = 'stable_recovery';

    -- Counts
    SELECT COUNT(*) INTO v_count_incoming FROM hospital_visits
    WHERE hospital_id = v_hospital_id
      AND status IN ('ambulance_dispatched', 'ambulance_en_route',
                     'ambulance_arrived_patient', 'transporting_to_hospital');

    SELECT COUNT(*) INTO v_count_in_er FROM hospital_visits
    WHERE hospital_id = v_hospital_id
      AND status IN ('arrived_at_er', 'triage', 'under_examination',
                     'treatment_in_progress', 'under_observation');

    SELECT COUNT(*) INTO v_count_recovery FROM hospital_visits
    WHERE hospital_id = v_hospital_id AND status = 'stable_recovery';

    RETURN json_build_object(
        'success', true,
        'counts', json_build_object(
            'incoming', v_count_incoming,
            'in_er', v_count_in_er,
            'recovery', v_count_recovery,
            'total', v_count_incoming + v_count_in_er + v_count_recovery
        ),
        'incoming', v_incoming,
        'in_er', v_in_er,
        'recovery', v_recovery
    );
END;
$function$;