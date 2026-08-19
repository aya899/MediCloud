-- =============================================================================
-- Function: public.update_patient_location
-- =============================================================================

CREATE OR REPLACE FUNCTION public.update_patient_location(p_lat double precision DEFAULT NULL::double precision, p_lng double precision DEFAULT NULL::double precision)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_patient_id     UUID;
    v_pending_visit  RECORD;
    v_dispatch_result JSON;
    v_service_key    TEXT;
    v_doctor_name    TEXT;
BEGIN
    v_patient_id := auth.uid();

    IF v_patient_id IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Authentication required');
    END IF;

    -- Validate coords if provided
    IF p_lat IS NOT NULL AND p_lng IS NOT NULL THEN
        IF p_lat < -90 OR p_lat > 90 OR p_lng < -180 OR p_lng > 180 THEN
            RETURN json_build_object('success', false, 'error', 'Invalid coordinates');
        END IF;

        -- Persist fresh GPS
        UPDATE patients
        SET home_latitude       = p_lat,
            home_longitude      = p_lng,
            location_updated_at = now()
        WHERE id = v_patient_id;
    END IF;
    -- NULL coords: skip the UPDATE, dispatch will fall back to stored coords


    -- Check if there is a pending visit waiting for this patient's location
    SELECT visit_id, session_id, trigger_reading_id, doctor_id
    INTO v_pending_visit
    FROM hospital_visits
    WHERE patient_id = v_patient_id
      AND status     = 'awaiting_patient_location'
    ORDER BY created_at DESC
    LIMIT 1;

    -- No pending visit — just a plain location update, nothing else to do
    IF v_pending_visit.visit_id IS NULL THEN
        RETURN json_build_object(
            'success', true,
            'dispatched', false,
            'message', 'Location updated'
        );
    END IF;

    -- Pending visit found — run dispatch using the fresh (or fallback) coords
    -- dispatch_ambulance reads home_latitude/home_longitude which we just updated
    v_dispatch_result := dispatch_ambulance(
        p_session_id         => v_pending_visit.session_id,
        p_reading_id         => v_pending_visit.trigger_reading_id,
        p_internal_doctor_id => v_pending_visit.doctor_id
    );

    IF NOT (v_dispatch_result->>'success')::boolean THEN
        -- Dispatch failed — don't leave patient stuck; surface the error
        RETURN json_build_object(
            'success',   false,
            'dispatched', false,
            'error',     'Location saved but dispatch failed: ' || (v_dispatch_result->>'error')
        );
    END IF;

    -- -------------------------------------------------------------------------
    -- Dispatch succeeded — fire SMS edge functions (same as original ER branch)
    -- -------------------------------------------------------------------------
    BEGIN
        v_service_key := public.get_service_role_key();

        SELECT first_name || ' ' || last_name INTO v_doctor_name
        FROM doctors WHERE doctor_id = v_pending_visit.doctor_id;

        IF v_service_key IS NOT NULL THEN
            -- SMS to hospital
            PERFORM net.http_post(
                url     := 'https://bbqgvoxvrojhcykbrvcn.supabase.co/functions/v1/chatbot-emergency-alert',
                headers := jsonb_build_object(
                    'Content-Type',  'application/json',
                    'Authorization', 'Bearer ' || v_service_key
                ),
                body := jsonb_build_object(
                    'trigger_type', 'doctor_decision',
                    'decision',     'ER',
                    'patient_id',   v_patient_id,
                    'doctor_name',  v_doctor_name,
                    'session_id',   v_pending_visit.session_id,
                    'reading_id',   v_pending_visit.trigger_reading_idو
                    'heart_rate',    v_heart_rate,
                    'blood_oxygen',  v_blood_oxygen,
                    'doctor_notes',  v_doctor_notes
                )
            );

            -- SMS tracking link to doctor and relatives
            PERFORM net.http_post(
                url     := 'https://bbqgvoxvrojhcykbrvcn.supabase.co/functions/v1/send-ambulance-tracking-sms',
                headers := jsonb_build_object(
                    'Content-Type',  'application/json',
                    'Authorization', 'Bearer ' || v_service_key
                ),
                body := jsonb_build_object(
                    'dispatch_id', v_dispatch_result->>'dispatch_id'
                )
            );
        END IF;
    EXCEPTION WHEN OTHERS THEN NULL;
    END;

    RETURN json_build_object(
        'success',        true,
        'dispatched',     true,
        'visit_id',       v_pending_visit.visit_id,
        'dispatch_id',    v_dispatch_result->>'dispatch_id',
        'tracking_token', v_dispatch_result->>'tracking_token',
        'location_source', v_dispatch_result->>'location_source'
    );
END;
$function$;