-- =============================================================================
-- Function: public.dispatch_ambulance
-- =============================================================================

CREATE OR REPLACE FUNCTION public.dispatch_ambulance(p_session_id uuid DEFAULT NULL::uuid, p_reading_id bigint DEFAULT NULL::bigint, p_internal_doctor_id uuid DEFAULT NULL::uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$DECLARE
    v_doctor_id       UUID;
    v_patient_id      UUID;
    v_patient         RECORD;
    v_doctor          RECORD;
    v_hospital        RECORD;
    v_distance_km     DOUBLE PRECISION;
    v_eta_to_patient  DOUBLE PRECISION;
    v_eta_to_hospital DOUBLE PRECISION;
    v_visit_id        UUID;
    v_dispatch_id     UUID;
    v_tracking_token  TEXT;
    v_relative        RECORD;
    v_patient_lat     DOUBLE PRECISION;
    v_patient_lng     DOUBLE PRECISION;

    -- 'home_address' | 'hospital_fallback'
    v_location_source TEXT;

    v_nearest_result   JSON;
    v_nearest_hospital JSON;
BEGIN
    -- -------------------------------------------------------------------------
    -- 1. VALIDATE INPUTS
    -- -------------------------------------------------------------------------
    IF p_session_id IS NULL AND p_reading_id IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Either session_id or reading_id is required');
    END IF;

    -- -------------------------------------------------------------------------
    -- 2. AUTH CHECK
    --
    --    Direct call (doctor via RPC)   → use auth.uid()
    --    Internal call (update_patient_location running as patient)
    --                                   → use p_internal_doctor_id from hospital_visits
    -- -------------------------------------------------------------------------
    IF p_internal_doctor_id IS NOT NULL THEN
        v_doctor_id := p_internal_doctor_id;
    ELSE
        v_doctor_id := auth.uid();
        IF v_doctor_id IS NULL THEN
            RETURN json_build_object('success', false, 'error', 'Authentication required');
        END IF;
    END IF;

    -- -------------------------------------------------------------------------
    -- 3. RESOLVE PATIENT ID FROM SESSION OR READING
    -- -------------------------------------------------------------------------
    IF p_session_id IS NOT NULL THEN
        SELECT patient_id INTO v_patient_id
        FROM diagnostic_sessions
        WHERE session_id = p_session_id;
    ELSE
        SELECT patient_id INTO v_patient_id
        FROM heart_health_readings
        WHERE id = p_reading_id;
    END IF;

    IF v_patient_id IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Patient not found for given session/reading');
    END IF;

    -- -------------------------------------------------------------------------
    -- 4. DUPLICATE DISPATCH GUARD
    -- -------------------------------------------------------------------------
    IF p_session_id IS NOT NULL AND EXISTS (
        SELECT 1 FROM hospital_visits
        WHERE session_id = p_session_id
          AND status NOT IN ('cancelled', 'awaiting_patient_location')
    ) THEN
        RETURN json_build_object('success', false, 'error', 'Ambulance already dispatched for this session');
    END IF;

    IF p_reading_id IS NOT NULL AND p_session_id IS NULL AND EXISTS (
        SELECT 1 FROM hospital_visits
        WHERE trigger_reading_id = p_reading_id
          AND status NOT IN ('cancelled', 'awaiting_patient_location')
    ) THEN
        RETURN json_build_object('success', false, 'error', 'Ambulance already dispatched for this reading');
    END IF;

    -- -------------------------------------------------------------------------
    -- 5. FETCH PATIENT RECORD
    -- -------------------------------------------------------------------------
    SELECT id, first_name, last_name, phone_number,
           home_latitude, home_longitude, location_updated_at,
           assigned_hospital_id, assigned_doctor_id
    INTO v_patient
    FROM patients
    WHERE id = v_patient_id;

    IF v_patient.id IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Patient record not found');
    END IF;

    IF v_patient.assigned_doctor_id != v_doctor_id THEN
        RETURN json_build_object('success', false, 'error', 'This patient is not assigned to you');
    END IF;

    -- -------------------------------------------------------------------------
    -- 6. RESOLVE PATIENT COORDINATES
    --
    --    home_latitude/home_longitude is now kept fresh by the patient app
    --    via update_patient_location() which fires on critical alert.
    --
    --    Priority:
    --      A) home_latitude/home_longitude (fresh GPS pushed by patient app)
    --         → location_source = 'home_address'
    --      B) No coords at all
    --         → location_source = 'hospital_fallback' (resolved in section 8)
    -- -------------------------------------------------------------------------
    IF v_patient.home_latitude IS NOT NULL AND v_patient.home_longitude IS NOT NULL THEN
        v_patient_lat     := v_patient.home_latitude;
        v_patient_lng     := v_patient.home_longitude;
        v_location_source := 'home_address';
    ELSE
        v_patient_lat     := NULL;
        v_patient_lng     := NULL;
        v_location_source := 'hospital_fallback'; -- confirmed in section 8
    END IF;

    -- -------------------------------------------------------------------------
    -- 7. FETCH DOCTOR NAME
    -- -------------------------------------------------------------------------
    SELECT first_name, last_name INTO v_doctor
    FROM doctors
    WHERE doctor_id = v_doctor_id;

    -- -------------------------------------------------------------------------
    -- 8. FIND BEST HOSPITAL
    --
    --    PATH 1: patient has coords → find_nearest_hospitals()
    --    PATH 2: no patient coords  → assigned hospital fallback
    -- -------------------------------------------------------------------------

    -- PATH 1: nearest hospital via find_nearest_hospitals()
    IF v_patient_lat IS NOT NULL AND v_patient_lng IS NOT NULL THEN
        v_nearest_result := find_nearest_hospitals(v_patient_lat, v_patient_lng, 1);

        IF (v_nearest_result->>'success')::boolean
           AND json_array_length(v_nearest_result->'hospitals') > 0
        THEN
            v_nearest_hospital := v_nearest_result->'hospitals'->0;

            SELECT h.hospital_id, h.name, h.address, h.city, h.phone,
                   h.latitude, h.longitude
            INTO v_hospital
            FROM hospitals h
            WHERE h.hospital_id = (v_nearest_hospital->>'hospital_id');

            v_distance_km     := (v_nearest_hospital->>'distance_km')::double precision;
            v_eta_to_patient  := (v_nearest_hospital->>'eta_minutes')::double precision;
            v_eta_to_hospital := ROUND((v_eta_to_patient * 2)::numeric, 1);
        END IF;
    END IF;

    -- PATH 2: no patient coords — fall back to assigned hospital
    IF v_hospital IS NULL AND v_patient.assigned_hospital_id IS NOT NULL THEN
        SELECT h.hospital_id, h.name, h.address, h.city, h.phone,
               h.latitude, h.longitude
        INTO v_hospital
        FROM hospitals h
        WHERE h.hospital_id = v_patient.assigned_hospital_id;

        IF v_hospital IS NOT NULL THEN
            IF v_hospital.latitude IS NOT NULL AND v_hospital.longitude IS NOT NULL THEN
                -- Pin patient to hospital so dispatch record is never NULL
                v_patient_lat     := v_hospital.latitude;
                v_patient_lng     := v_hospital.longitude;
                v_location_source := 'hospital_fallback';
                v_distance_km     := 0;
                v_eta_to_patient  := 5;
                v_eta_to_hospital := 10;
            ELSE
                RETURN json_build_object(
                    'success', false,
                    'error', 'Cannot dispatch ambulance — hospital "' ||
                             COALESCE(v_hospital.name, 'Unknown') ||
                             '" has no GPS coordinates configured.'
                );
            END IF;
        END IF;
    END IF;

    -- No hospital found at all
    IF v_hospital IS NULL THEN
        RETURN json_build_object(
            'success', false,
            'error', 'No hospital found — patient has no coordinates and no assigned hospital'
        );
    END IF;

    -- Safety net: ETAs should never be NULL at this point
    v_distance_km     := COALESCE(v_distance_km, 0);
    v_eta_to_patient  := COALESCE(v_eta_to_patient, 5);
    v_eta_to_hospital := COALESCE(v_eta_to_hospital, 10);

    -- -------------------------------------------------------------------------
    -- 9. GENERATE TRACKING TOKEN
    -- -------------------------------------------------------------------------
    v_tracking_token := 'AMB-' || upper(substr(
        md5(gen_random_uuid()::text || clock_timestamp()::text), 1, 8
    ));

    -- -------------------------------------------------------------------------
    -- 10. CREATE OR UPDATE HOSPITAL VISIT
    --
    --    If a row already exists with status 'awaiting_patient_location'
    --    (created by doctor_submit_decision), UPDATE it — don't insert a duplicate.
    --    Otherwise INSERT fresh (direct dispatch path).
    -- -------------------------------------------------------------------------
    UPDATE hospital_visits
    SET status      = 'ambulance_dispatched',
        hospital_id = v_hospital.hospital_id
    WHERE patient_id = v_patient_id
      AND status     = 'awaiting_patient_location'
    RETURNING visit_id INTO v_visit_id;

    -- No pending row found — direct dispatch path, insert fresh
    IF v_visit_id IS NULL THEN
        INSERT INTO hospital_visits (
            session_id, trigger_reading_id, patient_id, hospital_id, doctor_id, status
        ) VALUES (
            p_session_id, p_reading_id, v_patient_id,
            v_hospital.hospital_id, v_doctor_id, 'ambulance_dispatched'
        )
        RETURNING visit_id INTO v_visit_id;
    END IF;

    -- -------------------------------------------------------------------------
    -- 11. CREATE AMBULANCE DISPATCH RECORD
    -- -------------------------------------------------------------------------
    INSERT INTO ambulance_dispatches (
        visit_id,
        patient_lat, patient_lng,
        hospital_lat, hospital_lng,
        current_lat, current_lng,
        eta_minutes, distance_remaining_km,
        phase, tracking_token,
        expires_at
    ) VALUES (
        v_visit_id,
        v_patient_lat,
        v_patient_lng,
        v_hospital.latitude,
        v_hospital.longitude,
        v_hospital.latitude,  -- ambulance starts at hospital
        v_hospital.longitude,
        v_eta_to_patient,
        v_distance_km,
        'dispatched',
        v_tracking_token,
        now() + INTERVAL '6 hours'
    )
    RETURNING dispatch_id INTO v_dispatch_id;

    -- -------------------------------------------------------------------------
    -- 12. AUDIT LOG
    -- -------------------------------------------------------------------------
    BEGIN
        INSERT INTO visit_status_history (
            visit_id, old_status, new_status, changed_by_role, changed_by_id, notes
        ) VALUES (
            v_visit_id, NULL, 'ambulance_dispatched', 'doctor', v_doctor_id::text,
            'Ambulance dispatched by Dr. ' ||
            COALESCE(v_doctor.first_name || ' ' || v_doctor.last_name, 'Unknown') ||
            ' from ' || COALESCE(v_hospital.name, 'nearest hospital') ||
            ' [location_source: ' || v_location_source || ']' ||
            CASE
                WHEN v_patient.location_updated_at IS NOT NULL
                THEN ' [location_age: ' ||
                     EXTRACT(EPOCH FROM (now() - v_patient.location_updated_at))::int ||
                     's]'
                ELSE ' [location_age: unknown]'
            END
        );
    EXCEPTION WHEN OTHERS THEN NULL;
    END;

    -- -------------------------------------------------------------------------
    -- 13. NOTIFICATIONS
    -- -------------------------------------------------------------------------

    -- Patient
    BEGIN
        INSERT INTO patient_notifications (patient_id, notification_type, message, is_read)
        VALUES (
            v_patient_id,
            'ambulance_dispatched',
            '🚑 Ambulance dispatched from ' || COALESCE(v_hospital.name, 'nearby hospital') ||
            '! Estimated to reach you in ' || v_eta_to_patient || ' minutes.',
            false
        );
    EXCEPTION WHEN OTHERS THEN NULL;
    END;

    -- Hospital
    BEGIN
        INSERT INTO hospital_notifications (hospital_id, notification_type, title, message, is_read)
        VALUES (
            v_hospital.hospital_id,
            'incoming_ambulance',
            'INCOMING: Ambulance dispatched',
            '🚨 Patient ' || v_patient.first_name || ' ' || v_patient.last_name ||
            ' — ambulance dispatched by Dr. ' || v_doctor.first_name || ' ' || v_doctor.last_name ||
            '. Estimated arrival at ER: ~' || v_eta_to_hospital || ' minutes.',
            false
        );
    EXCEPTION WHEN OTHERS THEN NULL;
    END;

    -- Doctor
    BEGIN
        INSERT INTO doctor_notifications (doctor_id, notification_type, title, message, is_read)
        VALUES (
            v_doctor_id,
            'ambulance_dispatched',
            'Ambulance dispatched',
            '✅ Ambulance dispatched for ' || v_patient.first_name || ' ' || v_patient.last_name ||
            ' from ' || COALESCE(v_hospital.name, 'nearest hospital') ||
            '. ETA to patient: ' || v_eta_to_patient || ' min.' ||
            ' ETA to ER: ~' || v_eta_to_hospital || ' min.' ||
            ' [Location: ' || v_location_source || ']',
            false
        );
    EXCEPTION WHEN OTHERS THEN NULL;
    END;

    -- Relatives (SMS log)
    FOR v_relative IN
        SELECT relative_name, relative_phone, relative_email
        FROM patient_relatives
        WHERE patient_id = v_patient_id
          AND receive_emergency_alerts = true
    LOOP
        BEGIN
            INSERT INTO alert_notification_log (
                alert_id, recipient_type, recipient_name,
                recipient_phone, recipient_email, message, status
            ) VALUES (
                (SELECT alert_id FROM emergency_alerts
                 WHERE patient_id = v_patient_id
                 ORDER BY created_at DESC LIMIT 1),
                'relative',
                v_relative.relative_name,
                v_relative.relative_phone,
                v_relative.relative_email,
                '🚑 Ambulance dispatched for ' || v_patient.first_name ||
                ' from ' || COALESCE(v_hospital.name, 'nearest hospital') ||
                '. ETA: ' || v_eta_to_patient || ' min.' ||
                ' Track live: https://medicloud-live.vercel.app/track/' || v_tracking_token,
                'pending'
            );
        EXCEPTION WHEN OTHERS THEN NULL;
        END;
    END LOOP;

    -- -------------------------------------------------------------------------
    -- 14. RETURN RESULT
    -- -------------------------------------------------------------------------
    RETURN json_build_object(
        'success',            true,
        'visit_id',           v_visit_id,
        'dispatch_id',        v_dispatch_id,
        'tracking_token',     v_tracking_token,
        'location_source',    v_location_source,   -- 'home_address' | 'hospital_fallback'
        'location_age_seconds', CASE
            WHEN v_patient.location_updated_at IS NOT NULL
            THEN EXTRACT(EPOCH FROM (now() - v_patient.location_updated_at))::int
            ELSE NULL
        END,
        'hospital', json_build_object(
            'hospital_id', v_hospital.hospital_id,
            'name',        v_hospital.name,
            'address',     v_hospital.address,
            'latitude',    v_hospital.latitude,
            'longitude',   v_hospital.longitude
        ),
        'patient_location', json_build_object(
            'latitude',  v_patient_lat,
            'longitude', v_patient_lng
        ),
        'distance_km',    v_distance_km,
        'eta_to_patient', v_eta_to_patient,
        'eta_to_hospital', v_eta_to_hospital
    );
END;$function$;