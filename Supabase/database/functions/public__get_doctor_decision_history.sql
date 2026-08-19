-- =============================================================================
-- Function: public.get_doctor_decision_history
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_doctor_decision_history(p_decision text DEFAULT NULL::text, p_limit integer DEFAULT 10, p_offset integer DEFAULT 0)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_doctor_id   UUID;
  v_decisions   JSON;
  v_total       INTEGER;
  v_er_count    INTEGER;
  v_no_er_count INTEGER;
BEGIN
  v_doctor_id := auth.uid();

  IF NOT EXISTS (SELECT 1 FROM doctors WHERE doctor_id = v_doctor_id) THEN
    RETURN json_build_object('success', false, 'error', 'Doctor not found');
  END IF;

  IF p_decision IS NOT NULL AND p_decision NOT IN ('ER', 'no ER needed') THEN
    RETURN json_build_object('success', false, 'error', 'Decision filter must be ER or no ER needed');
  END IF;

  SELECT
    COUNT(*) FILTER (WHERE s.doctor_decision = 'ER'),
    COUNT(*) FILTER (WHERE s.doctor_decision = 'no ER needed')
  INTO v_er_count, v_no_er_count
  FROM diagnostic_sessions s
  JOIN patients p ON p.id = s.patient_id
  WHERE p.assigned_doctor_id = v_doctor_id
    AND s.doctor_decision IS NOT NULL;

  SELECT COUNT(*) INTO v_total
  FROM diagnostic_sessions s
  JOIN patients p ON p.id = s.patient_id
  WHERE p.assigned_doctor_id = v_doctor_id
    AND s.doctor_decision IS NOT NULL
    AND (p_decision IS NULL OR s.doctor_decision = p_decision);

  SELECT json_agg(
    json_build_object(
      'sessionId',      s.session_id,
      'decision',       s.doctor_decision,
      'notes',          s.doctor_notes,
      'triggerSource',  s.trigger_source,
      'severity',       s.overall_severity,
      'decidedAt',      s.completed_at,
      'startedAt',      s.started_at,
      'heartRate',      r.heart_rate,
      'bloodOxygen',    r.blood_oxygen,
      'patient', json_build_object(
        'patientId', p.id,
        'name',      p.first_name || ' ' || p.last_name,
        'age',       DATE_PART('year', AGE(p.birth_date))::INT,
        'bloodType', p.blood_type
      )
    )
    ORDER BY s.completed_at DESC
  )
  INTO v_decisions
  FROM diagnostic_sessions s
  JOIN patients p ON p.id = s.patient_id
  LEFT JOIN heart_health_readings r ON r.id = s.trigger_reading_id
  WHERE p.assigned_doctor_id = v_doctor_id
    AND s.doctor_decision IS NOT NULL
    AND (p_decision IS NULL OR s.doctor_decision = p_decision)
  LIMIT p_limit OFFSET p_offset;

  RETURN json_build_object(
    'success',   true,
    'total',     v_total,
    'stats', json_build_object(
      'totalER',   v_er_count,
      'totalNoER', v_no_er_count
    ),
    'limit',     p_limit,
    'offset',    p_offset,
    'decisions', COALESCE(v_decisions, '[]'::JSON)
  );
END;
$function$;