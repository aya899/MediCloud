-- =============================================================================
-- Function: public.create_emergency_alert
-- =============================================================================

CREATE OR REPLACE FUNCTION public.create_emergency_alert(p_patient_id uuid, p_device_id uuid, p_alert_type text, p_severity text, p_trigger_value jsonb, p_message text)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE 
  v_alert_id UUID;
  v_patient RECORD;
  v_relative RECORD;
  v_doctor RECORD;
  v_hospital RECORD;
BEGIN 
  -- Create alert
  INSERT INTO emergency_alerts(
    patient_id, device_id, alert_type, severity, trigger_value, message
  ) VALUES (
    p_patient_id, p_device_id, p_alert_type, p_severity, p_trigger_value, p_message
  ) RETURNING alert_id INTO v_alert_id;

  -- Get patient info 
  SELECT 
    p.id, 
    p.first_name || ' ' || p.last_name AS full_name, 
    p.phone_number,
    p.assigned_doctor_id,
    p.assigned_hospital_id
  INTO v_patient
  FROM patients p
  WHERE p.id = p_patient_id;

  -- Always notify patient
  IF v_patient.phone_number IS NOT NULL THEN 
    INSERT INTO alert_notification_log (alert_id, recipient_type, recipient_name, recipient_phone, message)
    VALUES (v_alert_id, 'patient', v_patient.full_name, v_patient.phone_number, p_message);
  END IF;

  -- Always notify relatives
  FOR v_relative IN 
    SELECT id, relative_name, relative_phone, relative_email
    FROM patient_relatives
    WHERE patient_id = p_patient_id
    AND receive_emergency_alerts = TRUE 
    AND is_verified = TRUE 
  LOOP 
    INSERT INTO alert_notification_log(alert_id, recipient_type, recipient_name, recipient_phone, recipient_email, message)
    VALUES (v_alert_id, 'relative', v_relative.relative_name, v_relative.relative_phone, v_relative.relative_email, 
            'ALERT for ' || v_patient.full_name || ': ' || p_message);
  END LOOP;

  -- IF CRITICAL: Notify hospital and doctor too 
  IF p_severity = 'critical' THEN   
    
    -- Notify assigned doctor 
    IF v_patient.assigned_doctor_id IS NOT NULL THEN 
      SELECT 
        d.doctor_id,
        d.phone_number,
        d.first_name || ' ' || d.last_name AS full_name 
      INTO v_doctor
      FROM doctors d   
      WHERE d.doctor_id = v_patient.assigned_doctor_id;

      IF v_doctor.phone_number IS NOT NULL THEN 
        INSERT INTO alert_notification_log(alert_id, recipient_type, recipient_name, recipient_phone, message) 
        VALUES (v_alert_id, 'doctor',v_doctor.full_name, v_doctor.phone_number,
                'CRITICAL ALERT for patient ' || v_patient.full_name || ': ' || p_message);
      END IF;
    END IF;

    -- Notify assigned hospital
    IF v_patient.assigned_hospital_id IS NOT NULL THEN
      SELECT 
        h.hospital_id,
        h.name,
        h.phone
      INTO v_hospital
      FROM hospitals h
      WHERE h.hospital_id = v_patient.assigned_hospital_id;
      
      IF v_hospital.phone IS NOT NULL THEN
        INSERT INTO alert_notification_log (alert_id, recipient_type, recipient_name, recipient_phone, message)
        VALUES (v_alert_id, 'hospital', v_hospital.name, v_hospital.phone,
                'CRITICAL ALERT for patient ' || v_patient.full_name || ' (ID: ' || p_patient_id || '): ' || p_message);
      END IF;
    END IF;
  END IF;

  -- In app notification for patient 
  INSERT INTO patient_notifications(patient_id, notification_type, message)
  VALUES (p_patient_id, 'emergency_alert', p_message);
 
  RETURN v_alert_id;
END;
$function$;