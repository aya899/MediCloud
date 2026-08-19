-- =============================================================================
-- Function: public.ingest_heart_reading
-- =============================================================================

CREATE OR REPLACE FUNCTION public.ingest_heart_reading(p_device_id uuid, p_heart_rate integer, p_blood_oxygen double precision DEFAULT NULL::double precision, p_battery_level integer DEFAULT NULL::integer, p_is_charging boolean DEFAULT NULL::boolean)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_patient_id        UUID;
    v_reading_id        BIGINT;
    v_status            public.health_status;
    v_session_id        UUID;
    v_existing_session  UUID;
    v_existing_alert_id UUID;
    v_existing_alert_sev TEXT;
    v_should_create_alert BOOLEAN := false;
    v_should_send_sms   BOOLEAN := false;
    v_trigger_type      TEXT;
    v_alert_type        TEXT;
    v_message           TEXT;
    v_last_sms_at       TIMESTAMPTZ;
    v_low_battery_notified BOOLEAN;
    v_alert_cooldown    INTERVAL := INTERVAL '5 minutes';
    v_sms_cooldown      INTERVAL := INTERVAL '15 minutes';
    v_service_key       TEXT;
BEGIN
    -- Find device + verify ownership
    SELECT patient_id INTO v_patient_id
    FROM wearable_devices 
    WHERE device_id = p_device_id;

    IF v_patient_id IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Device not found or not paired yet');
    END IF;

    IF v_patient_id != auth.uid() THEN
        RETURN json_build_object('success', false, 'error', 'Device does not belong to this patient');
    END IF;

    -- Validate vitals
    IF p_heart_rate <= 0 OR p_heart_rate > 300 THEN
        RETURN json_build_object('success', false, 'error', 'Invalid heart rate');
    END IF;

    IF p_blood_oxygen IS NOT NULL AND (p_blood_oxygen < 0 OR p_blood_oxygen > 100) THEN
        RETURN json_build_object('success', false, 'error', 'Invalid blood oxygen');
    END IF;

    -- Classify reading
    v_status := classify_heart_reading(v_patient_id, p_heart_rate, p_blood_oxygen);

    -- Store the reading
    INSERT INTO heart_health_readings (
        device_id, patient_id, heart_rate, blood_oxygen, reading_status
    ) VALUES (
        p_device_id, v_patient_id, p_heart_rate, p_blood_oxygen, v_status
    ) RETURNING id INTO v_reading_id;

    -- Update device state (preserve 'malfunction' status; auto-recover from offline)
    UPDATE wearable_devices 
    SET last_sync_at = NOW(),
        status = CASE 
            WHEN status = 'malfunction' THEN status 
            ELSE 'online'::device_status 
        END,
        battery_level = COALESCE(p_battery_level, battery_level),
        is_charging = COALESCE(p_is_charging, is_charging)
    WHERE device_id = p_device_id;

    -- Low battery notification (debounced 2 hours)
    IF p_battery_level IS NOT NULL AND p_battery_level <= 15 THEN
        SELECT EXISTS(
            SELECT 1 FROM patient_notifications
            WHERE patient_id = v_patient_id
              AND notification_type = 'device_battery_low'
              AND created_at > NOW() - INTERVAL '2 hours'
        ) INTO v_low_battery_notified;

        IF NOT v_low_battery_notified THEN
            INSERT INTO patient_notifications (patient_id, notification_type, message)
            VALUES (v_patient_id, 'device_battery_low',
                format('Your wearable battery is at %s%%. Please charge soon.', p_battery_level));
        END IF;
    END IF;

    -- Normal reading — early return, no alerts/sessions/SMS
    IF v_status = 'normal' THEN
        RETURN json_build_object(
            'success', true, 
            'reading_id', v_reading_id,
            'status', 'normal',
            'session_id', NULL,
            'alert_created', false
        );
    END IF;

    -- Abnormal reading — apply cooldowns
    v_trigger_type := CASE 
        WHEN v_status = 'critical' THEN 'wearable_critical'
        ELSE 'wearable_warning'
    END;

    -- COOLDOWN #1: Alert (5 min, with warning→critical escalation override)
    SELECT ea.alert_id, ea.severity::text
    INTO v_existing_alert_id, v_existing_alert_sev
    FROM emergency_alerts ea
    WHERE ea.patient_id = v_patient_id
      AND ea.is_acknowledged = false
      AND ea.created_at > NOW() - v_alert_cooldown
    ORDER BY ea.created_at DESC
    LIMIT 1;

    v_should_create_alert := (
        v_existing_alert_id IS NULL 
        OR (v_existing_alert_sev = 'warning' AND v_status = 'critical')
    );

    IF v_should_create_alert THEN
        v_alert_type := CASE
            WHEN v_status = 'critical' AND p_blood_oxygen IS NOT NULL AND p_blood_oxygen < 85 
                THEN 'critical_blood_oxygen'
            WHEN v_status = 'critical' THEN 'critical_heart_rate'
            WHEN p_blood_oxygen IS NOT NULL AND p_blood_oxygen < 90 
                THEN 'low_blood_oxygen'
            ELSE 'abnormal_heart_rate'
        END;

        v_message := format('%s: Heart Rate = %s BPM, SpO2 = %s%%',
            UPPER(v_status::text), p_heart_rate, COALESCE(p_blood_oxygen::text, 'N/A'));

        INSERT INTO emergency_alerts (
            patient_id, device_id, alert_type, severity,
            trigger_value, message
        ) VALUES (
            v_patient_id, p_device_id, v_alert_type, v_status::text,
            jsonb_build_object('heart_rate', p_heart_rate, 'blood_oxygen', p_blood_oxygen),
            v_message
        );
    END IF;

    -- COOLDOWN #2: Chatbot session (reuse if active in last 24h)
    SELECT ds.session_id INTO v_existing_session
    FROM diagnostic_sessions ds
    WHERE ds.patient_id = v_patient_id
      AND ds.status IN ('in_progress', 'awaiting_ai')
      AND ds.trigger_source IN ('wearable_warning', 'wearable_critical')
      AND ds.started_at > NOW() - INTERVAL '24 hours'
    ORDER BY ds.started_at DESC
    LIMIT 1;


    IF v_existing_session IS NOT NULL THEN
      v_session_id := v_existing_session;
    
    -- Update the open session and link it to the new reading immediately
      UPDATE diagnostic_sessions
      SET trigger_reading_id = v_reading_id
      WHERE session_id = v_existing_session;
    ELSE
      v_session_id := NULL;
    END IF;

    -- COOLDOWN #3: SMS to relatives (15 min)
    IF v_should_create_alert THEN
        SELECT MAX(anl.created_at) INTO v_last_sms_at
        FROM alert_notification_log anl
        JOIN emergency_alerts ea ON anl.alert_id = ea.alert_id
        WHERE ea.patient_id = v_patient_id
          AND anl.status = 'sent'
          AND anl.created_at > NOW() - v_sms_cooldown;

        v_should_send_sms := (v_last_sms_at IS NULL);

        IF v_should_send_sms THEN
            BEGIN
                -- Pull JWT from Vault (NOT hardcoded)
                v_service_key := public.get_service_role_key();

                IF v_service_key IS NOT NULL THEN
                    PERFORM net.http_post(
                        url := 'https://bbqgvoxvrojhcykbrvcn.supabase.co/functions/v1/chatbot-emergency-alert',
                        headers := jsonb_build_object(
                            'Content-Type', 'application/json',
                            'Authorization', 'Bearer ' || v_service_key
                        ),
                        body := jsonb_build_object(
                            'trigger_type', 'wearable_alert',
                            'patient_id', v_patient_id,
                            'session_id', v_session_id,
                            'heart_rate', p_heart_rate,
                            'blood_oxygen', p_blood_oxygen,
                            'severity', v_status::text,
                            'source', v_trigger_type
                        )
                    );
                END IF;
            EXCEPTION WHEN OTHERS THEN NULL;
            END;
        END IF;
    END IF;

    RETURN json_build_object(
        'success', true, 
        'reading_id', v_reading_id,
        'status', v_status::text, 
        'session_id', v_session_id,
        'alert_created', v_should_create_alert,
        'sms_sent', COALESCE(v_should_send_sms, false),
        'is_existing_session', (v_existing_session IS NOT NULL)
    );
END;
$function$;