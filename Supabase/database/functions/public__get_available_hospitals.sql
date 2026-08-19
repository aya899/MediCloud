-- =============================================================================
-- Function: public.get_available_hospitals
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_available_hospitals()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
BEGIN
    RETURN (
        SELECT COALESCE(json_agg(json_build_object(
            'hospital_id', h.hospital_id,
            'name', h.name,
            'address', COALESCE(h.address, 'Address not available'),
            'city', COALESCE(h.city, 'Not specified'),
            'phone', COALESCE(h.phone, 'No phone'),
            'image', COALESCE(h.logo_url, 'No image'),
            'description', COALESCE(h.description, 'No description'),
            'location_url', COALESCE(h.location_url, 'No url'),
            'email', h.email
        ) ORDER BY h.name), '[]'::json)
        FROM hospitals h
    );
END;
$function$;