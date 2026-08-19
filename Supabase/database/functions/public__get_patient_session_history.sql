-- =============================================================================
-- Function: public.get_patient_session_history
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_patient_session_history(p_patient_id uuid, p_limit integer DEFAULT 10, p_offset integer DEFAULT 0)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_sessions JSON;
  v_total    INTEGER;
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM doctor_patient_access
    WHERE doctor_id  = auth.uid()
      AND patient_id = p_patient_id
      AND expires_at > NOW()
  ) THEN
    RETURN json_build_object('success', false, 'error', 'PIN required to view patient history');
  END IF;

  SELECT COUNT(*) INTO v_total
  FROM diagnostic_sessions
  WHERE patient_id = p_patient_id;

  SELECT json_agg(
    json_build_object(
      'triggerSource',  s.trigger_source,
      'status',         s.status,
      'severity',       s.overall_severity,
      'startedAt',      s.started_at,
      'completedAt',    s.completed_at,
      'doctorDecision', s.doctor_decision,
      'doctorNotes',    s.doctor_notes,
      'heartRate',      r.heart_rate,
      'bloodOxygen',    r.blood_oxygen
    )
    ORDER BY s.started_at DESC
  )
  INTO v_sessions
  FROM diagnostic_sessions s
  LEFT JOIN heart_health_readings r ON r.id = s.trigger_reading_id
  WHERE s.patient_id = p_patient_id
  LIMIT p_limit OFFSET p_offset;

  RETURN json_build_object(
    'success',  true,
    'total',    v_total,
    'sessions', COALESCE(v_sessions, '[]'::JSON)
  );
END;
$function$;