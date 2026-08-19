-- =============================================================================
-- Function: public.browse_hospital_screen
-- =============================================================================

CREATE OR REPLACE FUNCTION public.browse_hospital_screen()
 RETURNS TABLE(h_id text, hospital_name text, address text, city text, phone_number text)
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
BEGIN
    RETURN QUERY
    SELECT 
        hospital_id,
        name,
        COALESCE(hospitals.address, 'العنوان غير متوفر'), -- عشان لو الداتا ناقصة ميطلعش Null
        COALESCE(hospitals.city, 'غير محدد'),
        COALESCE(hospitals.phone, 'بدون رقم تليفون')
    FROM 
        public.hospitals
    ORDER BY 
        name ASC; -- ترتيب أبجدي لسهولة البحث
END;
$function$;