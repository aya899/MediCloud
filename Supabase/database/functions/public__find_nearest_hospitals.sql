-- =============================================================================
-- Function: public.find_nearest_hospitals
-- =============================================================================

CREATE OR REPLACE FUNCTION public.find_nearest_hospitals(p_lat double precision, p_lng double precision, p_limit integer DEFAULT 3)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_result JSON;
BEGIN
    -- Validate coordinates exist
    IF p_lat IS NULL OR p_lng IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Coordinates are required');
    END IF;

    SELECT json_agg(nearby ORDER BY distance_km) INTO v_result
    FROM (
        SELECT json_build_object(
            'hospital_id', h.hospital_id,
            'name', h.name,
            'address', h.address,
            'city', h.city,
            'phone', h.phone,
            'latitude', h.latitude,
            'longitude', h.longitude,
            -- Haversine formula:
            -- 1. Convert lat/lng differences to radians
            -- 2. Apply Haversine: a = sin²(Δlat/2) + cos(lat1)·cos(lat2)·sin²(Δlng/2)
            -- 3. Distance = 2 × R × arcsin(√a)
            'distance_km', ROUND((
                2 * 6371 * asin(sqrt(
                    sin(radians(h.latitude - p_lat) / 2) ^ 2 +
                    cos(radians(p_lat)) * cos(radians(h.latitude)) *
                    sin(radians(h.longitude - p_lng) / 2) ^ 2
                ))
            )::numeric, 2),
            -- ETA = distance / speed × 60 (convert hours to minutes)
            -- 50 km/h = average city ambulance speed (Cairo traffic)
            'eta_minutes', ROUND((
                (2 * 6371 * asin(sqrt(
                    sin(radians(h.latitude - p_lat) / 2) ^ 2 +
                    cos(radians(p_lat)) * cos(radians(h.latitude)) *
                    sin(radians(h.longitude - p_lng) / 2) ^ 2
                )) / 50.0) * 60.0
            )::numeric, 1)
        ) AS nearby,
        -- We calculate distance again for ORDER BY
        -- (can't reference alias in same SELECT level)
        (2 * 6371 * asin(sqrt(
            sin(radians(h.latitude - p_lat) / 2) ^ 2 +
            cos(radians(p_lat)) * cos(radians(h.latitude)) *
            sin(radians(h.longitude - p_lng) / 2) ^ 2
        ))) AS distance_km
        FROM hospitals h
        -- Only hospitals that have GPS coordinates set
        WHERE h.latitude IS NOT NULL
          AND h.longitude IS NOT NULL
        ORDER BY distance_km ASC
        LIMIT p_limit
    ) sub;

    RETURN json_build_object(
        'success', true,
        'hospitals', COALESCE(v_result, '[]'::json)
    );
END;
$function$;