-- =============================================================================
-- Function: public.get_download_report_data
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_download_report_data(p_care_id text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
  result json;
BEGIN
  SELECT json_build_object(
    'created_at', cp.created_at,
    'diagnosis_details', cp.diagnosis_details,
    'visit_type', cp.visit_type,
    'clinical_notes', cp.clinical_notes,
    
    'patient', (SELECT to_jsonb(p) FROM patients p WHERE p.id = cp.patient_id LIMIT 1),
    
    'doctor', (SELECT to_jsonb(d) FROM doctors d WHERE d.doctor_id = cp.doctor_id LIMIT 1),
    
    'hospital', (SELECT to_jsonb(h) FROM hospitals h WHERE h.hospital_id = cp.hospital_id LIMIT 1),
    
    'medications', (SELECT json_agg(m) FROM medications m WHERE m.care_id::text = p_care_id),
    
    'lab_tests', (SELECT json_agg(lt) FROM lab_tests lt WHERE lt.care_id::text = p_care_id),
    
    'radiology', (SELECT json_agg(r) FROM radiology r WHERE r.care_id::text = p_care_id)
    
  ) INTO result
  FROM care_plans cp
  WHERE cp.id::text = p_care_id
  LIMIT 1;
  
  RETURN result;
END;
$function$;