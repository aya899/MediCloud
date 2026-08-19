-- =============================================================================
-- Function: public.check_health_reading_emergency
-- =============================================================================

CREATE OR REPLACE FUNCTION public.check_health_reading_emergency()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE 
  v_alert_type TEXT;
  v_severity TEXT;
  v_message TEXT;
BEGIN
  -- If the reading is normal, don't do anything
  IF NEW.reading_status NOT IN ('warning', 'critical') THEN 
    RETURN NEW;
  END IF;

  -- Determine alert type
  IF NEW.heart_rate IS NOT NULL AND (NEW.heart_rate < 50 OR NEW.heart_rate > 120) THEN  
    v_alert_type := 'critical_heart_rate';
  ELSE 
    v_alert_type := 'abnormal_pattern'; 
  END IF;

  -- Build message based on severity
  IF NEW.reading_status = 'critical' THEN 
    v_severity := 'critical';
    v_message := 'CRITICAL: Heart Rate ' || COALESCE(NEW.heart_rate::TEXT, 'N/A') || ' BPM';
    
    IF NEW.abnormal_percentage IS NOT NULL THEN 
      v_message := v_message || ', Abnormal Beats: ' || ROUND(NEW.abnormal_percentage::numeric, 1) || '%';
    END IF;
    
    v_message := v_message || '. Immediate attention required!!!';
  ELSE 
    v_severity := 'warning';
    v_message := ' WARNING: Heart Rate ' || COALESCE(NEW.heart_rate::TEXT, 'N/A') || ' BPM';
    
    IF NEW.abnormal_percentage IS NOT NULL THEN
      v_message := v_message || ', Abnormal beats: ' || ROUND(NEW.abnormal_percentage::numeric, 1) || '%';
    END IF;
    
    v_message := v_message || '. Please monitor.';
  END IF;

  -- Add baseline info if available
  IF NEW.baseline_hr IS NOT NULL THEN
    v_message := v_message || ' (Baseline: ' || NEW.baseline_hr || ', Δ' || COALESCE(NEW.delta_hr::TEXT, '0') || ')';
  END IF;

  -- Create the alert
  PERFORM create_emergency_alert(
    NEW.patient_id,
    NEW.device_id,
    v_alert_type,
    v_severity,
    jsonb_build_object(
      'heart_rate', NEW.heart_rate,
      'abnormal_percentage', NEW.abnormal_percentage,
      'baseline_hr', NEW.baseline_hr,
      'delta_hr', NEW.delta_hr
    ),
    v_message
  );
  
  RETURN NEW;
END;
$function$;