-- =============================================================================
-- Function: public.get_patient_symptom_summary
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_patient_symptom_summary(p_patient_id uuid)
 RETURNS TABLE(symptom_report text, reported_at timestamp with time zone, severity_level text)
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
BEGIN
  -- check PIN access
  IF NOT EXISTS (
    SELECT 1 FROM doctor_patient_access
    WHERE doctor_id  = auth.uid()
      AND patient_id = p_patient_id
      AND expires_at > NOW()
  ) THEN
    RAISE EXCEPTION 'PIN required to view patient symptoms';
  END IF;

  RETURN QUERY
  SELECT
    q.statement_text,
    ds.completed_at::TIMESTAMP WITH TIME ZONE,
    md.severity::TEXT
  FROM public.diagnostic_sessions ds
  JOIN public.session_responses    r  ON ds.session_id       = r.session_id
  JOIN public.chatbot_questions    q  ON r.question_id       = q.question_id
  LEFT JOIN public.medical_diagnoses md ON ds.final_diagnosis_id = md.diagnosis_id
  WHERE ds.patient_id   = p_patient_id
    AND r.answer        = TRUE
    AND q.is_gatekeeper = FALSE
  ORDER BY ds.completed_at DESC;
END;
$function$;