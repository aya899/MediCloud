-- =============================================================================
-- Function: public.get_tracking_data
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_tracking_data(p_token text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_dispatch RECORD;
    v_visit RECORD;
    v_timeline JSON;
BEGIN
    -- Validate token
    IF p_token IS NULL OR p_token = '' THEN
        RETURN json_build_object('success', false, 'error', 'Tracking token is required');
    END IF;

    -- Find dispatch by token
    SELECT dispatch_id, visit_id, patient_lat, patient_lng,
           hospital_lat, hospital_lng,
           current_lat, current_lng,
           speed, heading, eta_minutes, distance_remaining_km,
           phase,expires_at
    INTO v_dispatch
    FROM ambulance_dispatches
    WHERE tracking_token = p_token;

    IF v_dispatch IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Invalid or expired tracking link');
    END IF;

    IF v_dispatch.expires_at IS NOT NULL AND v_dispatch.expires_at < now() THEN
    RETURN json_build_object(
        'success', true,
        'is_active', false,
        'reason', 'expired',
        'message', 'This tracking link has expired'
    );
    END IF;

    -- NULL coordinate guard — prevent (0,0) Atlantic Ocean bug
    IF v_dispatch.current_lat IS NULL OR v_dispatch.current_lng IS NULL
       OR v_dispatch.hospital_lat IS NULL OR v_dispatch.hospital_lng IS NULL
       OR v_dispatch.patient_lat IS NULL OR v_dispatch.patient_lng IS NULL THEN
        RETURN json_build_object(
            'success', false,
            'error', 'Ambulance location data is temporarily unavailable. Please try again shortly.'
        );
    END IF;

    -- Get visit info (safe data only)
    SELECT hv.visit_id, hv.status, hv.created_at,
           p.first_name AS patient_first_name,  
           h.name AS hospital_name,
           h.address AS hospital_address,
           h.phone AS hospital_phone
    INTO v_visit
    FROM hospital_visits hv
    JOIN patients p ON p.id = hv.patient_id
    JOIN hospitals h ON h.hospital_id = hv.hospital_id
    WHERE hv.visit_id = v_dispatch.visit_id;

    -- Check if visit is closed
    IF v_visit.status IN ('discharged', 'admitted_inpatient', 'transferred', 'cancelled') THEN
        RETURN json_build_object(
            'success', true,
            'is_active', false,
            'status', v_visit.status,
            'patient_first_name', v_visit.patient_first_name,
            'hospital_name', v_visit.hospital_name,
            'message', CASE v_visit.status
                WHEN 'discharged' THEN 'Patient has been discharged'
                WHEN 'cancelled' THEN 'Visit was cancelled'
                ELSE 'Visit has ended'
            END
        );
    END IF;

    -- Get timeline (status labels only, no medical notes)
    SELECT COALESCE(json_agg(
        json_build_object(
            'status', vsh.new_status,
            'timestamp', vsh.created_at
        ) ORDER BY vsh.created_at ASC
    ), '[]'::json) INTO v_timeline
    FROM visit_status_history vsh
    WHERE vsh.visit_id = v_visit.visit_id;

    RETURN json_build_object(
        'success', true,
        'is_active', true,
        'patient_first_name', v_visit.patient_first_name,
        'hospital', json_build_object(
            'name', v_visit.hospital_name,
            'address', v_visit.hospital_address,
            'phone', v_visit.hospital_phone
        ),
        'ambulance', json_build_object(
            'current_lat', v_dispatch.current_lat,
            'current_lng', v_dispatch.current_lng,
            'patient_lat', v_dispatch.patient_lat,
            'patient_lng', v_dispatch.patient_lng,
            'hospital_lat', v_dispatch.hospital_lat,
            'hospital_lng', v_dispatch.hospital_lng,
            'eta_minutes', COALESCE(v_dispatch.eta_minutes, 0),
            'distance_remaining_km', COALESCE(v_dispatch.distance_remaining_km, 0),
            'phase', v_dispatch.phase
        ),
        'visit_status', v_visit.status,
        'timeline', v_timeline
    );
END;
$function$;