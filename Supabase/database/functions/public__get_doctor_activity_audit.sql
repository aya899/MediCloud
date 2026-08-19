-- =============================================================================
-- Function: public.get_doctor_activity_audit
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_doctor_activity_audit(p_doctor_id uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
BEGIN
  RETURN (
    SELECT json_build_object(
      'summary', json_build_object(
        'doctor_name',        'Dr. '||d.first_name||' '||d.last_name,
        'doctor_email',       u.email,
        'specialization',     COALESCE(sdl.specialization, 'General'),
        'month',              TO_CHAR(NOW()-INTERVAL '1 month','Mon YYYY'),
        'ehr_accesses',       (SELECT COUNT(*) FROM pin_attempt_logs WHERE doctor_id=p_doctor_id AND attempted_at>=DATE_TRUNC('month',NOW()-INTERVAL '1 month') AND attempted_at<DATE_TRUNC('month',NOW())),
        'care_plans_issued',  (SELECT COUNT(*) FROM care_plans WHERE doctor_id=p_doctor_id AND created_at>=DATE_TRUNC('month',NOW()-INTERVAL '1 month') AND created_at<DATE_TRUNC('month',NOW())),
        'er_dispatches',      (SELECT COUNT(*) FROM emergency_alerts ea WHERE ea.patient_id IN(SELECT id FROM patients WHERE assigned_doctor_id=p_doctor_id) AND ea.severity='critical' AND ea.created_at>=DATE_TRUNC('month',NOW()-INTERVAL '1 month') AND ea.created_at<DATE_TRUNC('month',NOW()))
      ),
      'chart_data', (
        SELECT json_agg(json_build_object('label',TO_CHAR(week_b,'DD Mon'),'care_plans',cp_count,'emergencies',em_count) ORDER BY week_b)
        FROM(
          SELECT DATE_TRUNC('week',gs.slot) week_b,
                 COUNT(DISTINCT cp.id) cp_count,
                 COUNT(DISTINCT ea.alert_id) em_count
          FROM generate_series(DATE_TRUNC('month',NOW()-INTERVAL '1 month'),DATE_TRUNC('month',NOW()),INTERVAL '1 week') gs(slot)
          LEFT JOIN care_plans cp ON cp.doctor_id=p_doctor_id AND DATE_TRUNC('week',cp.created_at)=DATE_TRUNC('week',gs.slot)
          LEFT JOIN emergency_alerts ea ON ea.patient_id IN(SELECT id FROM patients WHERE assigned_doctor_id=p_doctor_id) AND ea.severity='critical' AND DATE_TRUNC('week',ea.created_at)=DATE_TRUNC('week',gs.slot)
          GROUP BY week_b
        ) w
      ),
      'rows', (
        SELECT json_agg(json_build_object('action',action_type,'count',action_count,'category',cat))
        FROM(
          SELECT 'EHR PIN Accesses' action_type, COUNT(*)::text action_count, 'Privacy' cat
          FROM pin_attempt_logs WHERE doctor_id=p_doctor_id AND attempted_at>=DATE_TRUNC('month',NOW()-INTERVAL '1 month') AND attempted_at<DATE_TRUNC('month',NOW())
          UNION ALL
          SELECT 'Care Plans Issued', COUNT(*)::text, 'Clinical'
          FROM care_plans WHERE doctor_id=p_doctor_id AND created_at>=DATE_TRUNC('month',NOW()-INTERVAL '1 month') AND created_at<DATE_TRUNC('month',NOW())
          UNION ALL
          SELECT 'Lab Results Viewed', COUNT(*)::text, 'Diagnostic'
          FROM lab_results WHERE doctor_id=p_doctor_id AND created_at>=DATE_TRUNC('month',NOW()-INTERVAL '1 month') AND created_at<DATE_TRUNC('month',NOW())
          UNION ALL
          SELECT 'ER Dispatches', COUNT(*)::text, 'Emergency'
          FROM emergency_alerts WHERE patient_id IN(SELECT id FROM patients WHERE assigned_doctor_id=p_doctor_id) AND severity='critical' AND created_at>=DATE_TRUNC('month',NOW()-INTERVAL '1 month') AND created_at<DATE_TRUNC('month',NOW())
        ) a
      )
    )
    FROM doctors d
    LEFT JOIN syndicate_doctors_list sdl ON sdl.syndicate_number = d.syndicate_number
    LEFT JOIN auth.users u ON u.id = d.doctor_id
    WHERE d.doctor_id = p_doctor_id
  );
END;$function$;