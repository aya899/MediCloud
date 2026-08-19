-- =============================================================================
-- Function: public.get_patient_full_report
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_patient_full_report(p_patient_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
  _result jsonb;
  _patient_record RECORD;
BEGIN
  SELECT p.* INTO _patient_record FROM patients p WHERE p.id = p_patient_id;

  SELECT jsonb_build_object(
    'metadata', jsonb_build_object(
      'generated_at', TO_CHAR(NOW(), 'DD/MM/YYYY'),
      'generated_time', TO_CHAR(NOW() AT TIME ZONE 'Africa/Cairo', 'HH12:MI AM'),
      'report_title', 'Patient Full Report'
    ),
    
    'patient', jsonb_build_object(
      'name', COALESCE(_patient_record.first_name || ' ' || _patient_record.last_name, 'N/A'),
      'id', 'MCD-' || SUBSTRING(p_patient_id::text FROM 1 FOR 8),
      'dob', COALESCE(TO_CHAR(_patient_record.birth_date, 'YYYY-MM-DD'), 'N/A'),
      'age', COALESCE(EXTRACT(YEAR FROM age(CURRENT_DATE, _patient_record.birth_date)), 0),
      'gender', COALESCE(_patient_record.gender::text, 'N/A'),
      'blood', COALESCE(_patient_record.blood_type::text, 'N/A'),
      'phone', COALESCE(_patient_record.phone_number, 'N/A'),
      'address', 'N/A'
    ),

    'risk_factors', COALESCE((
      SELECT jsonb_agg(jsonb_build_object(
        'factor', diagnosis_name,
        'category', 'Clinical Risk',
        'severity', severity,
        'since', TO_CHAR(started_at, 'YYYY-MM'),
        'status', 'Active'
      ))
      FROM (
        SELECT md.diagnosis_name, md.severity, ds.started_at 
        FROM diagnostic_sessions ds
        JOIN medical_diagnoses md ON md.diagnosis_id = ds.final_diagnosis_id
        WHERE ds.patient_id = p_patient_id AND md.diagnosis_name IS NOT NULL
        LIMIT 5
      ) sub
    ), '[]'::jsonb),

    'risk_donut', COALESCE((
      SELECT jsonb_agg(jsonb_build_object('name', severity, 'value', cnt))
      FROM (
        SELECT md.severity AS severity, COUNT(*) AS cnt 
        FROM diagnostic_sessions ds 
        JOIN medical_diagnoses md ON md.diagnosis_id = ds.final_diagnosis_id 
        WHERE ds.patient_id = p_patient_id AND md.severity IS NOT NULL
        GROUP BY md.severity
      ) sub
    ), '[]'::jsonb),

    'doctor', COALESCE((
      SELECT jsonb_build_object(
        'name', 'Dr. ' || d.first_name || ' ' || d.last_name,
        'specialty', COALESCE(d.bio, 'Internal Medicine'),
        'license', d.syndicate_number,
        'hospital', h.name,
        'contact', d.phone_number
      )
      FROM doctor_patient_access dpa
      JOIN doctors d ON d.doctor_id = dpa.doctor_id
      LEFT JOIN hospitals h ON h.hospital_id = d.hospital_id
      WHERE dpa.patient_id = p_patient_id LIMIT 1
    ), '{}'::jsonb),

    'insurance', COALESCE((
      SELECT jsonb_build_object(
        'provider', ip.name,
        'policy', pic.insurance_number,
        'plan', pic.plan_type,
        'valid', TO_CHAR(pic.coverage_end_date, 'YYYY-MM-DD'),
        'status', CASE WHEN pic.is_active THEN 'Active' ELSE 'Expired' END
      )
      FROM patient_insurance_coverage pic
      JOIN insurance_providers ip ON ip.id = pic.provider_id
      WHERE pic.patient_id = p_patient_id LIMIT 1
    ), '{}'::jsonb),

    'vitals', COALESCE((
      SELECT jsonb_agg(jsonb_build_object(
        'sign', 'Heart Rate', 'value', heart_rate || ' bpm', 'range', '60-100 bpm', 
        'status', CASE WHEN heart_rate > 100 THEN 'Elevated' ELSE 'Normal' END, 
        'at', TO_CHAR(created_at, 'YYYY-MM-DD HH24:MI')
      ))
      FROM (SELECT heart_rate, created_at FROM heart_health_readings WHERE patient_id = p_patient_id ORDER BY created_at DESC LIMIT 5) sub
    ), '[]'::jsonb),

    'hr_trend', COALESCE((
      SELECT jsonb_agg(jsonb_build_object('d', TO_CHAR(created_at, 'Mon DD'), 'v', heart_rate))
      FROM (SELECT created_at, heart_rate FROM heart_health_readings WHERE patient_id = p_patient_id ORDER BY created_at DESC LIMIT 14) sub
    ), '[]'::jsonb),

    'spo2_trend', COALESCE((
      SELECT jsonb_agg(jsonb_build_object('d', TO_CHAR(created_at, 'Mon DD'), 'v', blood_oxygen))
      FROM (SELECT created_at, COALESCE(blood_oxygen, 95) AS blood_oxygen FROM heart_health_readings WHERE patient_id = p_patient_id ORDER BY created_at DESC LIMIT 7) sub
    ), '[]'::jsonb),

    'device_donut', COALESCE((
      SELECT jsonb_agg(jsonb_build_object('name', COALESCE(status::text, 'Unknown'), 'value', cnt))
      FROM (
        SELECT status, COUNT(*) AS cnt FROM wearable_devices WHERE patient_id = p_patient_id GROUP BY status
      ) sub
    ), '[]'::jsonb),

    'ai_sessions', COALESCE((
      SELECT jsonb_agg(jsonb_build_object(
        'id', row_num, 'date', TO_CHAR(started_at, 'YYYY-MM-DD'),
        'trigger', trigger_source, 'complaint', 'Dynamic Session',
        'confidence', COALESCE(ROUND(probability_score::numeric * 100), 90) || '%',
        'outcome', overall_severity
      ))
      FROM (SELECT row_number() over() AS row_num, started_at, trigger_source, probability_score, overall_severity FROM diagnostic_sessions WHERE patient_id = p_patient_id ORDER BY started_at DESC LIMIT 4) sub
    ), '[]'::jsonb),

    'trigger_donut', COALESCE((
      SELECT jsonb_agg(jsonb_build_object('name', trigger_source, 'value', cnt))
      FROM (
        SELECT trigger_source, COUNT(*) AS cnt FROM diagnostic_sessions WHERE patient_id = p_patient_id AND trigger_source IS NOT NULL GROUP BY trigger_source
      ) sub
    ), '[]'::jsonb),

    'severity_bar', COALESCE((
      SELECT jsonb_agg(jsonb_build_object('name', overall_severity, 'count', cnt))
      FROM (
        SELECT overall_severity, COUNT(*) AS cnt FROM diagnostic_sessions WHERE patient_id = p_patient_id AND overall_severity IS NOT NULL GROUP BY overall_severity
      ) sub
    ), '[]'::jsonb),

    'alerts', COALESCE((
      SELECT jsonb_agg(jsonb_build_object(
        'dt', TO_CHAR(created_at, 'YYYY-MM-DD HH24:MI'),
        'type', alert_type, 'sev', severity, 'trigger', 'System Trigger', 'response', COALESCE(acknowledged_by_name, 'Pending'),
        'time', COALESCE(ROUND(EXTRACT(EPOCH FROM (acknowledged_at - created_at)) / 60, 0) || ' min', 'N/A')
      ))
      FROM (SELECT created_at, alert_type, severity, acknowledged_by_name, acknowledged_at FROM emergency_alerts WHERE patient_id = p_patient_id ORDER BY created_at DESC LIMIT 4) sub
    ), '[]'::jsonb),

    'response_bar', COALESCE((
      SELECT jsonb_agg(jsonb_build_object(
        'label', TO_CHAR(created_at, 'Mon DD'),
        'time', COALESCE(ROUND(EXTRACT(EPOCH FROM (acknowledged_at - created_at)) / 60, 0), 0)
      ))
      FROM (SELECT created_at, acknowledged_at FROM emergency_alerts WHERE patient_id = p_patient_id ORDER BY created_at DESC LIMIT 6) sub
    ), '[]'::jsonb),

    'visits', COALESCE((
      SELECT jsonb_agg(jsonb_build_object(
        'date', TO_CHAR(started_at, 'YYYY-MM-DD'),
        'hospital', COALESCE(hospital_name, 'MediCloud Virtual'),
        'dept', COALESCE(bio, 'General Practice'),
        'reason', trigger_source,
        'dur', 'Standard',
        'out', COALESCE(diagnosis_name, 'Review')
      ))
      FROM (
        SELECT ds.started_at, h.name AS hospital_name, d.bio, ds.trigger_source, md.diagnosis_name
        FROM diagnostic_sessions ds
        LEFT JOIN medical_diagnoses md ON md.diagnosis_id = ds.final_diagnosis_id
        LEFT JOIN doctor_patient_access dpa ON dpa.patient_id = p_patient_id
        LEFT JOIN doctors d ON d.doctor_id = dpa.doctor_id
        LEFT JOIN hospitals h ON h.hospital_id = d.hospital_id
        WHERE ds.patient_id = p_patient_id
        ORDER BY ds.started_at DESC
        LIMIT 3
      ) sub
    ), '[]'::jsonb),

    'labs', COALESCE((
      SELECT jsonb_agg(jsonb_build_object(
        'test', test_name, 'result', 'Recorded', 'ref', 'N/A', 'unit', unit, 'flag', 'Norm'
      ))
      FROM (SELECT lt.name AS test_name, lt.unit FROM lab_results lr JOIN lab_test_types lt ON lt.id = lr.test_type_id WHERE lr.patient_id = p_patient_id LIMIT 7) sub
    ), '[]'::jsonb),

    'care_plan', COALESCE((
      SELECT jsonb_agg(jsonb_build_object(
       'goal',         'Care Plan ' || rn::text,
       'intervention', 'See attached PDF',
       'freq',         'As prescribed',
       'target',       TO_CHAR(created_at + INTERVAL '30 days', 'YYYY-MM-DD'),
       'progress',     status
      ))
     FROM (
       SELECT created_at, status,
           row_number() OVER (ORDER BY created_at DESC) AS rn
       FROM care_plans 
       WHERE patient_id = p_patient_id 
       LIMIT 3
     ) sub
    ), '[]'::jsonb),
 
    'emergency_contacts', COALESCE((
      SELECT jsonb_agg(jsonb_build_object(
        'name', relative_name, 'rel', relationship_to_patient, 'phone', relative_phone, 'priority', CASE WHEN receive_emergency_alerts THEN 'Primary' ELSE 'Secondary' END
      ))
      FROM (SELECT relative_name, relationship_to_patient, relative_phone, receive_emergency_alerts FROM patient_relatives WHERE patient_id = p_patient_id LIMIT 3) sub
    ), '[]'::jsonb)
  ) INTO _result;

  RETURN _result;
END;
$function$;