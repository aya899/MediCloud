-- =============================================================================
-- Function: public.get_wearable_device_dashboard
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_wearable_device_dashboard(p_patient_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
AS $function$
  DECLARE
    _result jsonb;
    _total_readings numeric;
    _total_alerts numeric;
  BEGIN
    SELECT NULLIF(COUNT(*), 0) INTO _total_readings 
    FROM heart_health_readings WHERE patient_id = p_patient_id;

    SELECT NULLIF(COUNT(*), 0) INTO _total_alerts 
    FROM emergency_alerts WHERE patient_id = p_patient_id;

    SELECT jsonb_build_object(
      'page_1', jsonb_build_object(
        'patient', (
          SELECT jsonb_build_object(
            'id', 'PT-' || SUBSTRING(p_patient_id::text, 1, 5),
            'name', first_name || ' ' || last_name,
            'gender', COALESCE(gender::text, 'Not Specified'),
            'age', EXTRACT(YEAR FROM AGE(CURRENT_DATE, birth_date))
          ) FROM patients WHERE id = p_patient_id
        ),
        'hourly', COALESCE((
          SELECT jsonb_agg(jsonb_build_object('label', hr_label, 'pct', ROUND((cnt / COALESCE(_total_readings,1)) * 100)))
          FROM (
            SELECT TO_CHAR(DATE_TRUNC('hour', created_at), 'HH12:00 AM') as hr_label, COUNT(*) as cnt
            FROM heart_health_readings WHERE patient_id = p_patient_id GROUP BY hr_label ORDER BY cnt DESC LIMIT 6
          ) sub
        ), '[]'::jsonb),
        
        'severity', COALESCE((
          SELECT jsonb_agg(jsonb_build_object('label', severity, 'pct', ROUND((cnt / COALESCE(_total_alerts,1)) * 100)))
          FROM (
            SELECT severity, COUNT(*) as cnt FROM emergency_alerts WHERE patient_id = p_patient_id GROUP BY severity ORDER BY cnt DESC
          ) sub
        ), '[]'::jsonb),

        'text', (
          SELECT jsonb_build_object(
            'start', TO_CHAR(MIN(created_at), 'HH12:00 PM'),
            'end', TO_CHAR(MAX(created_at), 'HH12:00 PM'),
            'hr', COALESCE(ROUND(AVG(heart_rate)), 0)
          )
          FROM heart_health_readings WHERE patient_id = p_patient_id AND reading_status != 'normal'
        )
      ),

      'page_2', jsonb_build_object(
        'scatter', COALESCE((
          SELECT jsonb_agg(s) FROM (
            SELECT jsonb_build_object('x', TO_CHAR(created_at, 'DD/MM HH12:MI AM'), 'y', heart_rate) as s
            FROM heart_health_readings 
            WHERE patient_id = p_patient_id 
            ORDER BY created_at DESC LIMIT 20
          ) sub
        ), '[]'::jsonb),
        
        'summary', 'The patient had ' || COALESCE(_total_alerts, 0) || ' alerts recently.',
        
        'alertHours', COALESCE((
          SELECT jsonb_agg(jsonb_build_object('hour', hr_label, 'count', cnt)) FROM (
            SELECT TO_CHAR(DATE_TRUNC('hour', created_at), 'HH12:00 AM') as hr_label, COUNT(*) as cnt
            FROM emergency_alerts WHERE patient_id = p_patient_id GROUP BY hr_label ORDER BY cnt DESC LIMIT 5
          ) sub
        ), '[]'::jsonb)
      ),

      'page_3', jsonb_build_object(
        'hr', jsonb_build_object(
          'curr', COALESCE((SELECT ROUND(AVG(heart_rate)) FROM heart_health_readings WHERE patient_id = p_patient_id AND created_at >= now() - interval '1 month'), 0),
          'last', COALESCE((SELECT ROUND(AVG(heart_rate)) FROM heart_health_readings WHERE patient_id = p_patient_id AND created_at >= now() - interval '2 months' AND created_at < now() - interval '1 month'), 0)
        ),
        'o2', jsonb_build_object(
          'curr', COALESCE((SELECT ROUND(AVG(blood_oxygen)::numeric, 1) FROM heart_health_readings WHERE patient_id = p_patient_id AND created_at >= now() - interval '1 month'), 0),
          'last', COALESCE((SELECT ROUND(AVG(blood_oxygen)::numeric, 1) FROM heart_health_readings WHERE patient_id = p_patient_id AND created_at >= now() - interval '2 months' AND created_at < now() - interval '1 month'), 0)
        ),
        'bp', jsonb_build_object(
          'curr', COALESCE((SELECT resting_bp_systolic FROM patients WHERE id = p_patient_id), 120),
          'last', null
        )
      ),

      'page_4', jsonb_build_object(
        'timestamps', COALESCE((
          SELECT jsonb_agg(t) FROM (
            SELECT jsonb_build_object(
              'ts', TO_CHAR(created_at, 'DD/MM HH12:MI AM'),
              'hr', heart_rate,
              'o2', blood_oxygen,
              'status', reading_status,
              'note', ''
            ) as t
            FROM heart_health_readings 
            WHERE patient_id = p_patient_id 
            ORDER BY created_at DESC LIMIT 10
          ) sub
        ), '[]'::jsonb),
        'date', TO_CHAR(NOW(), 'MM/DD/YYYY')
      )
    ) INTO _result;

    RETURN _result;
  END;
  $function$;