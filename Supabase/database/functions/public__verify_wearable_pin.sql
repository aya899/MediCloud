-- =============================================================================
-- Function: public.verify_wearable_pin
-- =============================================================================

CREATE OR REPLACE FUNCTION public.verify_wearable_pin(p_pin text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_device RECORD;
    v_patient_id UUID;
    v_existing_device_id UUID;
    v_old_device RECORD;
    v_failed_attempts INT;
    v_last_failed_at TIMESTAMPTZ;
    v_block_window_minutes INT := 30;
    v_max_attempts INT := 3;
    v_seconds_remaining INT;
BEGIN
    v_patient_id := auth.uid();

    IF v_patient_id IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Authentication required');
    END IF;

    -- BRUTE FORCE CHECK — block if 3+ failures in last 30 min
    SELECT COUNT(*), MAX(attempted_at)
    INTO v_failed_attempts, v_last_failed_at
    FROM wearable_pairing_attempts
    WHERE patient_id = v_patient_id
      AND was_successful = false
      AND attempted_at > NOW() - (v_block_window_minutes || ' minutes')::INTERVAL;

    IF v_failed_attempts >= v_max_attempts THEN
        v_seconds_remaining := EXTRACT(EPOCH FROM (
            v_last_failed_at + (v_block_window_minutes || ' minutes')::INTERVAL - NOW()
        ))::INT;

        RETURN json_build_object(
            'success', false,
            'error', format(
                'Too many failed attempts. Try again in %s minutes.',
                CEIL(v_seconds_remaining / 60.0)::INT
            ),
            'is_blocked', true,
            'failed_attempts', v_failed_attempts,
            'unlock_in_seconds', GREATEST(v_seconds_remaining, 0),
            'unlock_at', v_last_failed_at + (v_block_window_minutes || ' minutes')::INTERVAL
        );
    END IF;


    -- Block if patient already has an active device
    SELECT device_id INTO v_existing_device_id
    FROM wearable_devices
    WHERE patient_id = v_patient_id
      AND status = 'online'
    LIMIT 1;

    IF v_existing_device_id IS NOT NULL THEN
        RETURN json_build_object(
            'success', false,
            'error', 'You already have an active device connected.',
            'device_id', v_existing_device_id
        );
    END IF;

    -- ====================================================
    -- Find unpaired device with this PIN
    -- ====================================================
    SELECT device_id, device_name, manufacturer, model_number,
           firmware_version, pairing_pin, pin_expires_at, status, patient_id
    INTO v_device
    FROM wearable_devices
    WHERE pairing_pin = p_pin
      AND status = 'offline'
    LIMIT 1;

    --  INVALID PIN — log failure
    IF v_device.device_id IS NULL THEN
        INSERT INTO wearable_pairing_attempts (patient_id, attempted_pin, was_successful)
        VALUES (v_patient_id, p_pin, false);

        -- Recount AFTER inserting (so user sees accurate "X attempts remaining")
        SELECT COUNT(*) INTO v_failed_attempts
        FROM wearable_pairing_attempts
        WHERE patient_id = v_patient_id
          AND was_successful = false
          AND attempted_at > NOW() - (v_block_window_minutes || ' minutes')::INTERVAL;

        IF v_failed_attempts >= v_max_attempts THEN
            RETURN json_build_object(
                'success', false,
                'error', format(
                    'Too many failed attempts. Try again in %s minutes.',
                    v_block_window_minutes
                ),
                'is_blocked', true,
                'failed_attempts', v_failed_attempts,
                'unlock_in_seconds', v_block_window_minutes * 60
            );
        END IF;

        RETURN json_build_object(
            'success', false,
            'error', 'Invalid PIN. Check the code on your watch (it refreshes every 90 seconds).',
            'failed_attempts', v_failed_attempts,
            'attempts_remaining', v_max_attempts - v_failed_attempts
        );
    END IF;

    --  PIN belongs to another patient — log failure (security: don't reveal this)
    IF v_device.patient_id IS NOT NULL AND v_device.patient_id != v_patient_id THEN
        INSERT INTO wearable_pairing_attempts (patient_id, attempted_pin, was_successful)
        VALUES (v_patient_id, p_pin, false);

        RETURN json_build_object(
            'success', false,
            'error', 'Invalid PIN. Check the code on your watch.'
        );
    END IF;

    --  PIN expired — don't count as wrong attempt (auto-regen happens server-side)
    IF v_device.pin_expires_at < NOW() THEN
        RETURN json_build_object(
            'success', false,
            'error', 'PIN has expired. A new code is now showing on your watch.'
        );
    END IF;

    -- ====================================================
    -- SUCCESS — link patient + activate device
    -- ====================================================
    UPDATE wearable_devices
    SET status = 'online',
        patient_id = v_patient_id,
        pairing_pin = NULL,
        pin_expires_at = NULL,
        last_sync_at = NOW()
    WHERE device_id = v_device.device_id;

    -- Log successful attempt + clear all prior failures (fresh slate)
    INSERT INTO wearable_pairing_attempts (patient_id, attempted_pin, was_successful)
    VALUES (v_patient_id, p_pin, true);

    DELETE FROM wearable_pairing_attempts
    WHERE patient_id = v_patient_id
      AND was_successful = false;

    -- Clean up old offline devices (unlink FKs first to avoid constraint errors)
    FOR v_old_device IN
        SELECT device_id FROM wearable_devices
        WHERE patient_id = v_patient_id
          AND device_id != v_device.device_id
          AND status = 'offline'
    LOOP
        UPDATE emergency_alerts SET device_id = NULL WHERE device_id = v_old_device.device_id;
        UPDATE heart_health_readings SET device_id = NULL WHERE device_id = v_old_device.device_id;
        DELETE FROM wearable_devices WHERE device_id = v_old_device.device_id;
    END LOOP;

    INSERT INTO patient_notifications (patient_id, notification_type, message)
    VALUES (
        v_patient_id,
        'device_status',
        'Your wearable device "' || v_device.device_name || '" is now connected and monitoring your health.'
    );

    RETURN json_build_object(
        'success', true,
        'device_id', v_device.device_id,
        'device_name', v_device.device_name,
        'manufacturer', v_device.manufacturer,
        'model_number', v_device.model_number,
        'message', 'Device connected successfully! Health monitoring is now active.'
    );
END;
$function$;