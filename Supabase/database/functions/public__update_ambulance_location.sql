-- =============================================================================
-- Function: public.update_ambulance_location
-- =============================================================================

CREATE OR REPLACE FUNCTION public.update_ambulance_location(p_dispatch_id uuid, p_lat double precision, p_lng double precision, p_speed double precision DEFAULT 0, p_heading double precision DEFAULT 0)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_dispatch RECORD;
    v_dest_lat DOUBLE PRECISION;
    v_dest_lng DOUBLE PRECISION;
    v_distance_km DOUBLE PRECISION;
    v_eta_minutes DOUBLE PRECISION;
BEGIN
    -- Validate coordinates
    IF p_lat IS NULL OR p_lng IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Latitude and longitude are required');
    END IF;

    IF p_lat < -90 OR p_lat > 90 OR p_lng < -180 OR p_lng > 180 THEN
        RETURN json_build_object('success', false, 'error', 'Invalid coordinates');
    END IF;

    -- Get current dispatch info
    SELECT dispatch_id, phase, hospital_lat, hospital_lng, patient_lat, patient_lng
    INTO v_dispatch
    FROM ambulance_dispatches
    WHERE dispatch_id = p_dispatch_id;

    IF v_dispatch IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Dispatch not found');
    END IF;

    -- Don't update if already completed
    IF v_dispatch.phase IN ('arrived_at_hospital', 'completed') THEN
        RETURN json_build_object('success', false, 'error', 'Dispatch already completed');
    END IF;

    -- Determine destination based on current phase
    IF v_dispatch.phase IN ('dispatched', 'en_route_to_patient') THEN
        v_dest_lat := COALESCE(v_dispatch.patient_lat, v_dispatch.hospital_lat);
        v_dest_lng := COALESCE(v_dispatch.patient_lng, v_dispatch.hospital_lng);
    ELSE
        v_dest_lat := v_dispatch.hospital_lat;
        v_dest_lng := v_dispatch.hospital_lng;
    END IF;

    -- Safety check: if destination is still NULL, can't calculate
    IF v_dest_lat IS NULL OR v_dest_lng IS NULL THEN
        RETURN json_build_object(
            'success', false, 
            'error', 'Destination coordinates are missing'
        );
    END IF;

    -- Calculate remaining distance to destination (Haversine)
    v_distance_km := 2 * 6371 * asin(sqrt(
        sin(radians(v_dest_lat - p_lat) / 2) ^ 2 +
        cos(radians(p_lat)) * cos(radians(v_dest_lat)) *
        sin(radians(v_dest_lng - p_lng) / 2) ^ 2
    ));

    -- Calculate new ETA
    v_eta_minutes := GREATEST(ROUND((v_distance_km / 50.0 * 60.0)::numeric, 1), 0.1);

    -- Update the dispatch record
    UPDATE ambulance_dispatches
    SET current_lat = p_lat,
        current_lng = p_lng,
        speed = COALESCE(p_speed, 0),
        heading = COALESCE(p_heading, 0),
        distance_remaining_km = ROUND(v_distance_km::numeric, 2),
        eta_minutes = v_eta_minutes
    WHERE dispatch_id = p_dispatch_id;

    RETURN json_build_object(
        'success', true,
        'distance_remaining_km', ROUND(v_distance_km::numeric, 2),
        'eta_minutes', v_eta_minutes
    );
END;
$function$;