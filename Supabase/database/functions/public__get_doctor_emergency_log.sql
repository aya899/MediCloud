-- =============================================================================
-- Function: public.get_doctor_emergency_log
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_doctor_emergency_log(p_doctor_id uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
BEGIN
  RETURN (
    SELECT json_build_object(
      'summary', json_build_object(
        'doctor_name',  'Dr. '||d.first_name||' '||d.last_name,
        'report_date',  TO_CHAR(CURRENT_DATE-1,'DD Mon YYYY'),
        'total_events', COUNT(ea.id),
        'resolved',     COUNT(ea.id) FILTER(WHERE ea.is_resolved=TRUE),
        'sent_to_er',   COUNT(ea.id) FILTER(WHERE ea.triage_decision='send_to_er'),
        'no_hospital',  COUNT(ea.id) FILTER(WHERE ea.triage_decision='no_hospital')
      ),
      'chart_data', (
        SELECT json_agg(json_build_object('label',INITCAP(severity),'value',COUNT(*)))
        FROM emergency_alerts
        WHERE patient_id IN(SELECT id FROM patients WHERE assigned_doctor_id=p_doctor_id)
          AND created_at>=NOW()-INTERVAL '24 hours'
        GROUP BY severity
      ),
      'rows', (
        SELECT json_agg(json_build_object(
          'patient',  pat.first_name||' '||pat.last_name,
          'time',     TO_CHAR(ea2.created_at,'HH24:MI'),
          'severity', INITCAP(ea2.severity),
          'trigger',  ea2.trigger_type,
          'hr',       ea2.heart_rate_at_alert,'spo2',ea2.spo2_at_alert,
          'decision', COALESCE(ea2.triage_decision,'Pending'),
          'status',   CASE WHEN ea2.is_resolved THEN 'Resolved' ELSE 'Active' END
        ) ORDER BY ea2.created_at DESC)
        FROM emergency_alerts ea2 JOIN patients pat ON pat.id=ea2.patient_id
        WHERE pat.assigned_doctor_id=p_doctor_id AND ea2.created_at>=NOW()-INTERVAL '24 hours'
      )
    )
    FROM doctors d
    LEFT JOIN emergency_alerts ea
      ON ea.patient_id IN(SELECT id FROM patients WHERE assigned_doctor_id=p_doctor_id)
      AND ea.created_at>=NOW()-INTERVAL '24 hours'
    WHERE d.id=p_doctor_id GROUP BY d.first_name,d.last_name
  );
END;$function$;