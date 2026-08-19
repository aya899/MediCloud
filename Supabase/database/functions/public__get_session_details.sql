-- =============================================================================
-- Function: public.get_session_details
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_session_details(p_session_id uuid DEFAULT NULL::uuid, p_reading_id bigint DEFAULT NULL::bigint)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_doctor_id            UUID;
  v_result               JSON;
  v_session_from_reading UUID;
BEGIN
  v_doctor_id := auth.uid();

  IF v_doctor_id IS NULL THEN
    RETURN json_build_object('success', false, 'error', 'Authentication required');
  END IF;

  IF p_session_id IS NULL AND p_reading_id IS NULL THEN
    RETURN json_build_object('success', false, 'error', 'Either session_id or reading_id is required');
  END IF;

  -- ── Check if session exists for this reading ──────────────
  IF p_reading_id IS NOT NULL AND p_session_id IS NULL THEN
    SELECT ds.session_id INTO v_session_from_reading
    FROM diagnostic_sessions ds
    JOIN patients p ON p.id = ds.patient_id
    WHERE ds.trigger_reading_id  = p_reading_id
      AND ds.status != 'completed'
      AND p.assigned_doctor_id = v_doctor_id
    ORDER BY ds.started_at DESC
    LIMIT 1;

    IF v_session_from_reading IS NOT NULL THEN
      p_session_id := v_session_from_reading;
    END IF;
  END IF;

  --PATH A: session exists 
  IF p_session_id IS NOT NULL THEN

    SELECT json_build_object(
      'sessionId',       ds.session_id,
      'triggerSource',   ds.trigger_source,
      'status',          ds.status,
      'overallSeverity', ds.overall_severity,
      'startedAt',       ds.started_at,
      'linkedReadingId', ds.trigger_reading_id,

      -- Flutter uses this to decide Realtime vs static
      'isWearablePath',  ds.trigger_source != 'manual',

      --Patient status in chatbot
      -- wearable: did patient open chatbot after alert?
      'patientChatStatus', CASE
        WHEN ds.trigger_source != 'manual' THEN
          CASE
            WHEN ds.status = 'cancelled' THEN 'declined'
            WHEN EXISTS (
              SELECT 1 FROM session_responses sr
              WHERE sr.session_id = ds.session_id
            ) THEN 'chatting'         -- patient is answering
            WHEN ds.status = 'completed' THEN 'completed'
            ELSE 'waiting'            -- patient hasn't opened yet
          END
        ELSE 'manual'                 -- PATH B: patient initiated
      END,

      'availableActions', CASE
        WHEN ds.trigger_source = 'manual'
          THEN '["complete_review"]'::JSON
        ELSE '["send_to_er", "no_er_needed"]'::JSON
      END,

      'patient', json_build_object(
        'patientId',       p.id,
        'firstName',       p.first_name,
        'lastName',        p.last_name,
        'age',             DATE_PART('year', AGE(p.birth_date))::INT,
        'gender',          p.gender,
        'bloodType',       p.blood_type,
        'phone',           p.phone_number,
        'hasDiabetes',     p.has_diabetes,
        'hasHypertension', p.has_hypertension,
        'isSmoker',        p.is_smoker
      ),

      -- Live readings for wearable path
      'liveReadings', CASE
        WHEN ds.trigger_source != 'manual' THEN (
          SELECT COALESCE(json_agg(
            json_build_object(
              'heartRate',  r.heart_rate,
              'spO2',       r.blood_oxygen,
              'status',     r.reading_status,
              'recordedAt', r.created_at
            )
            ORDER BY r.created_at DESC
          ), '[]'::JSON)
          FROM heart_health_readings r
          WHERE r.patient_id = p.id
            AND r.created_at > NOW() - INTERVAL '30 minutes'
          LIMIT 10
        )
        ELSE NULL
      END,

      -- Symptoms with question text from chatbot_questions
      -- PATH A (wearable): returns what exists so far → Realtime adds more
      -- PATH B (manual):   returns all symptoms ready on load
      'symptoms', COALESCE(
        (
          SELECT json_agg(
            json_build_object(
              'symptom',    q.statement_text,  
              'answeredAt', sr.created_at
            )
            ORDER BY sr.created_at ASC
          )
          FROM session_responses sr
          JOIN chatbot_questions q
            ON q.question_id    = sr.question_id
          WHERE sr.session_id   = ds.session_id
            AND sr.answer       = true           -- only true
            AND q.is_gatekeeper = false          -- not gatekeeper
        ),
        '[]'::JSON
      ),

      -- symptoms_summary for manual path
      'symptomsSummary', CASE
        WHEN ds.trigger_source = 'manual' THEN ds.symptoms_summary
        ELSE NULL
      END,

      'relatives', (
        SELECT COALESCE(json_agg(
          json_build_object(
            'name',         rel.relative_name,
            'phone',        rel.relative_phone,
            'relationship', rel.relationship_to_patient
          )
        ), '[]'::JSON)
        FROM patient_relatives rel
        WHERE rel.patient_id               = p.id
          AND rel.receive_emergency_alerts  = true
      )
    )
    INTO v_result
    FROM diagnostic_sessions ds
    JOIN patients p ON p.id = ds.patient_id
    WHERE ds.session_id        = p_session_id
      AND p.assigned_doctor_id = v_doctor_id;

    IF v_result IS NULL THEN
      RETURN json_build_object('success', false, 'error', 'Session not found or not your patient');
    END IF;

  --PATH A: no session (patient declined or app closed)
  ELSE

    SELECT json_build_object(
      'sessionId',           NULL,
      'triggerSource',       'wearable',
      'status',              'no_session',
      'isWearablePath',      true,
      'patientChatStatus',   'no_response',    -- patient didn't open app
      'symptomsSummary',     NULL,
      'symptoms',            '[]'::JSON,
      'availableActions',    '["send_to_er", "no_er_needed"]'::JSON,

      'patient', json_build_object(
        'patientId',       p.id,
        'firstName',       p.first_name,
        'lastName',        p.last_name,
        'age',             DATE_PART('year', AGE(p.birth_date))::INT,
        'gender',          p.gender,
        'bloodType',       p.blood_type,
        'phone',           p.phone_number,
        'hasDiabetes',     p.has_diabetes,
        'hasHypertension', p.has_hypertension,
        'isSmoker',        p.is_smoker
      ),

      'triggerReading', json_build_object(
        'readingId',  r.id,
        'heartRate',  r.heart_rate,
        'spO2',       r.blood_oxygen,
        'status',     r.reading_status,
        'recordedAt', r.created_at
      ),

      'liveReadings', (
        SELECT COALESCE(json_agg(
          json_build_object(
            'heartRate',  rr.heart_rate,
            'spO2',       rr.blood_oxygen,
            'status',     rr.reading_status,
            'recordedAt', rr.created_at
          )
          ORDER BY rr.created_at DESC
        ), '[]'::JSON)
        FROM heart_health_readings rr
        WHERE rr.patient_id = p.id
          AND rr.created_at > NOW() - INTERVAL '30 minutes'
        LIMIT 10
      ),

      'relatives', (
        SELECT COALESCE(json_agg(
          json_build_object(
            'name',         rel.relative_name,
            'phone',        rel.relative_phone,
            'relationship', rel.relationship_to_patient
          )
        ), '[]'::JSON)
        FROM patient_relatives rel
        WHERE rel.patient_id               = p.id
          AND rel.receive_emergency_alerts  = true
      )
    )
    INTO v_result
    FROM heart_health_readings r
    JOIN patients p ON p.id = r.patient_id
    WHERE r.id                 = p_reading_id
      AND p.assigned_doctor_id = v_doctor_id;

    IF v_result IS NULL THEN
      RETURN json_build_object('success', false, 'error', 'Reading not found or not your patient');
    END IF;

  END IF;

  RETURN json_build_object('success', true, 'session', v_result);
END;
$function$;