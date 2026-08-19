-- =============================================================================
-- Function: public.get_doctor_home_screen
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_doctor_home_screen(p_doctor_id text)
 RETURNS TABLE(doctor_name text, total_assigned_patients bigint, pending_critical_alerts bigint, last_urgent_patient_name text, last_urgent_message text)
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    v_doctor_uuid UUID;
BEGIN
    v_doctor_uuid := p_doctor_id::UUID;

    RETURN QUERY
    SELECT 
        (d.first_name || ' ' || d.last_name)::TEXT as doctor_name,
        (SELECT COUNT(*) FROM public.patients WHERE assigned_doctor_id = v_doctor_uuid) as total_patients,
        (SELECT COUNT(*) FROM public.emergency_alerts ea 
         JOIN public.patients p ON ea.patient_id = p.id 
         WHERE p.assigned_doctor_id = v_doctor_uuid AND ea.severity = 'critical' AND ea.is_acknowledged = false) as critical_alerts,
        (SELECT (p2.first_name || ' ' || p2.last_name)::TEXT 
         FROM public.emergency_alerts ea2
         JOIN public.patients p2 ON ea2.patient_id = p2.id
         WHERE p2.assigned_doctor_id = v_doctor_uuid AND ea2.is_acknowledged = false
         ORDER BY ea2.created_at DESC LIMIT 1) as last_patient,
        (SELECT ea3.message FROM public.emergency_alerts ea3
         JOIN public.patients p3 ON ea3.patient_id = p3.id
         WHERE p3.assigned_doctor_id = v_doctor_uuid AND ea3.is_acknowledged = false
         ORDER BY ea3.created_at DESC LIMIT 1) as last_msg
    FROM 
        public.doctors d
    WHERE 
        d.doctor_id = v_doctor_uuid;
END;
$function$;