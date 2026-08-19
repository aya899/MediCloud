-- =============================================================================
-- Function: public.get_patient_profile
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_patient_profile(p_patient_id text)
 RETURNS TABLE(full_name text, email_address text, birth_date date, gender_text text, blood_group text, physical_stats text, chronic_conditions text, insurance_status text, member_since timestamp with time zone)
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    v_patient_uuid UUID;
BEGIN
    v_patient_uuid := p_patient_id::UUID;

    RETURN QUERY
    SELECT 
        (p.first_name || ' ' || p.last_name)::TEXT,
        pr.email,
        p.birth_date,
        p.gender::TEXT,
        COALESCE(p.blood_type::TEXT, 'Not Specified'),
        ('Height: ' || p.height || 'cm, Weight: ' || p.weight || 'kg')::TEXT,
        (CASE WHEN p.has_diabetes THEN 'Diabetes ' ELSE '' END || 
         CASE WHEN p.has_hypertension THEN 'Hypertension' ELSE '' END)::TEXT,
        CASE WHEN p.is_insurance_verified THEN 'Verified' ELSE 'Under Review' END,
        p.created_at
    FROM 
        public.patients p
    JOIN 
        public.profiles pr ON p.id = pr.id
    WHERE 
        p.id = v_patient_uuid;
END;
$function$;