-- =============================================================================
-- Function: public.get_health_insights_data
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_health_insights_data(p_patient_id text)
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
               WHERE d.doctor_id = (SELECT assigned_doctor_id FROM patients WHERE id::text = p_patient_id LIMIT 1) LIMIT 1),
               
    'latest_reading', (SELECT to_jsonb(r) FROM heart_health_readings r WHERE r.patient_id::text = p_patient_id ORDER BY created_at DESC LIMIT 1)
  ) INTO result;
  
  RETURN result;
END;
$function$;