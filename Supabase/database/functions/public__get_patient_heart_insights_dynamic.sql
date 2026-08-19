-- =============================================================================
-- Function: public.get_patient_heart_insights_dynamic
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_patient_heart_insights_dynamic(p_patient_id uuid, p_range text, p_selected_date date DEFAULT NULL::date)
 RETURNS TABLE(avg_hr numeric, avg_spo2 numeric, min_hr numeric, max_hr numeric, period timestamp with time zone)
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
  v_start_date TIMESTAMP;
  v_end_date   TIMESTAMP;
BEGIN
  -- check patient access
  IF NOT EXISTS (
    SELECT 1 FROM doctor_patient_access
    WHERE doctor_id  = auth.uid()
      AND patient_id = p_patient_id
      AND expires_at > NOW()
  ) THEN
    RAISE EXCEPTION 'PIN required to view patient insights';
  END IF;

  IF p_selected_date IS NOT NULL THEN
    IF p_selected_date = CURRENT_DATE THEN
      v_end_date   := NOW();
      v_start_date := CASE
        WHEN p_range = 'D'  THEN NOW() - INTERVAL '1 day'
        WHEN p_range = 'W'  THEN NOW() - INTERVAL '7 days'
        WHEN p_range = 'M'  THEN NOW() - INTERVAL '1 month'
        WHEN p_range = '3M' THEN NOW() - INTERVAL '3 months'
        ELSE NOW() - INTERVAL '1 day'
      END;
    ELSE
      v_end_date := (p_selected_date + INTERVAL '1 day')::TIMESTAMP;
      IF    p_range = 'D'  THEN v_start_date := p_selected_date::TIMESTAMP;
      ELSIF p_range = 'W'  THEN v_start_date := v_end_date - INTERVAL '7 days';
      ELSIF p_range = 'M'  THEN v_start_date := v_end_date - INTERVAL '1 month';
      ELSIF p_range = '3M' THEN v_start_date := v_end_date - INTERVAL '3 months';
      END IF;
    END IF;
  ELSE
    v_end_date   := NOW();
    v_start_date := CASE
      WHEN p_range = 'D'  THEN NOW() - INTERVAL '1 day'
      WHEN p_range = 'W'  THEN NOW() - INTERVAL '7 days'
      WHEN p_range = 'M'  THEN NOW() - INTERVAL '1 month'
      WHEN p_range = '3M' THEN NOW() - INTERVAL '3 months'
      ELSE NOW() - INTERVAL '1 day'
    END;
  END IF;

  RETURN QUERY
  SELECT
    ROUND(AVG(heart_rate), 1)::NUMERIC,
    ROUND(AVG(blood_oxygen)::NUMERIC, 1),
    MIN(heart_rate)::NUMERIC,
    MAX(heart_rate)::NUMERIC,
    DATE_TRUNC(
      CASE WHEN p_range = 'D' THEN 'hour' ELSE 'day' END,
      created_at
    ) AS time_slot
  FROM public.heart_health_readings
  WHERE patient_id  = p_patient_id
    AND created_at >= v_start_date
    AND created_at <= v_end_date
  GROUP BY time_slot
  ORDER BY time_slot ASC;
END;
$function$;