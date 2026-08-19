-- =============================================================================
-- Function: public.get_my_active_visit
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_my_active_visit()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_patient_id UUID;
    v_visit RECORD;
    v_ambulance RECORD;
    v_timeline JSON;
BEGIN
    v_patient_id := auth.uid();
    IF v_patient_id IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Authentication required');
    END IF;

    -- Find active visit (not discharged/cancelled/admitted/transferred)
    SELECT hv.visit_id, hv.session_id, hv.hospital_id, hv.doctor_id,
           hv.status, hv.discharge_summary, hv.created_at,
           h.name AS hospital_name, h.address AS hospital_address,
           h.phone AS hospital_phone,
           d.first_name AS doctor_first_name, d.last_name AS doctor_last_name
    INTO v_visit
    FROM hospital_visits hv
    JOIN hospitals h ON h.hospital_id = hv.hospital_id
    LEFT JOIN doctors d ON d.doctor_id = hv.doctor_id
    WHERE hv.patient_id = v_patient_id
      AND hv.status NOT IN ('discharged', 'admitted_inpatient', 'transferred', 'cancelled')
    ORDER BY hv.created_at DESC
    LIMIT 1;

    -- No active visit
    IF v_visit IS NULL THEN
        RETURN json_build_object(
            'success', true,
            'has_active_visit', false
        );
    END IF;

    -- Get ambulance data
    SELECT dispatch_id, patient_lat, patient_lng,
           hospital_lat, hospital_lng,
           current_lat, current_lng,
           speed, heading, eta_minutes, distance_remaining_km,
           phase, tracking_token
    INTO v_ambulance
    FROM ambulance_dispatches
    WHERE visit_id = v_visit.visit_id
    ORDER BY created_at DESC
    LIMIT 1;

    -- Get status timeline
    SELECT COALESCE(json_agg(
        json_build_object(
            'status', vsh.new_status,
            'notes', vsh.notes,
            'timestamp', vsh.created_at
        ) ORDER BY vsh.created_at ASC
    ), '[]'::json) INTO v_timeline
    FROM visit_status_history vsh
    WHERE vsh.visit_id = v_visit.visit_id;

    RETURN json_build_object(
        'success', true,
        'has_active_visit', true,
        'visit', json_build_object(
            'visit_id', v_visit.visit_id,
            'status', v_visit.status,
            'created_at', v_visit.created_at,
            'hospital', json_build_object(
                'hospital_id', v_visit.hospital_id,
                'name', v_visit.hospital_name,
                'address', v_visit.hospital_address,
                'phone', v_visit.hospital_phone
            ),
            'doctor', json_build_object(
                'first_name', v_visit.doctor_first_name,
                'last_name', v_visit.doctor_last_name
            )
        ),
        'ambulance', CASE WHEN v_ambulance IS NOT NULL THEN json_build_object(
            'dispatch_id', v_ambulance.dispatch_id,
            'patient_lat', v_ambulance.patient_lat,
            'patient_lng', v_ambulance.patient_lng,
            'hospital_lat', v_ambulance.hospital_lat,
            'hospital_lng', v_ambulance.hospital_lng,
            'current_lat', v_ambulance.current_lat,
            'current_lng', v_ambulance.current_lng,
            'speed', v_ambulance.speed,
            'heading', v_ambulance.heading,
            'eta_minutes', v_ambulance.eta_minutes,
            'distance_remaining_km', v_ambulance.distance_remaining_km,
            'phase', v_ambulance.phase,
            'tracking_token', v_ambulance.tracking_token
        ) ELSE NULL END,
        'timeline', v_timeline
    );
END;
$function$;