-- =============================================================================
-- Function: public.get_medicloud_report_data
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_medicloud_report_data(p_patient_id text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
  result json;
BEGIN
  SELECT json_build_object(
    'patient', (SELECT to_jsonb(p) FROM patients p WHERE p.id::text = p_patient_id LIMIT 1),
    
    'doctor', (SELECT to_jsonb(d) FROM doctors d 
               WHERE d.doctor_id = (SELECT assigned_doctor_id FROM patients WHERE id::text = p_patient_id) LIMIT 1),
    
    'readings', (SELECT json_agg(r ORDER BY r.created_at) FROM heart_health_readings r 
                 WHERE r.patient_id::text = p_patient_id 
                 AND r.created_at >= NOW() - INTERVAL '14 days')
  ) INTO result;
  
  RETURN result;
END;
$function$;