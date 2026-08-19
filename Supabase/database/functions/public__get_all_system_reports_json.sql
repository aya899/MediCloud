-- =============================================================================
-- Function: public.get_all_system_reports_json
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_all_system_reports_json(p_recipient_id text DEFAULT NULL::text, p_recipient_role text DEFAULT NULL::text, p_report_type text DEFAULT NULL::text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    v_result JSON;
BEGIN
    SELECT json_agg(
        json_build_object(
            'id',             sr.id,
            'title',          sr.title,
            'report_type',    sr.report_type,
            'recipient_role', sr.recipient_role,
            'recipient_id',   sr.recipient_id,
            'pdf_url',        sr.file_url,
            'is_read',        sr.is_read,
            'read_at',        sr.read_at,
            'report_date',    DATE(sr.created_at),
            'created_at',     sr.created_at,
            'report_to', CASE sr.report_type
                WHEN 'daily_vitals_summary'             THEN ARRAY['patient']
                WHEN 'emergency_alert_report'           THEN ARRAY['patient','doctor','hospital']
                WHEN 'chatbot_session_summary'          THEN ARRAY['patient','doctor']
                WHEN 'care_plan_acknowledgement_report' THEN ARRAY['doctor']
                WHEN 'lab_result_notification'          THEN ARRAY['patient','doctor']
                WHEN 'insurance_claim_status_report'    THEN ARRAY['patient','hospital']
                WHEN 'doctor_emergency_case_log'        THEN ARRAY['doctor']
                WHEN 'hospital_daily_operations_report' THEN ARRAY['hospital']
                WHEN 'hospital_emergency_log'           THEN ARRAY['hospital']
                WHEN 'doctor_activity_audit_log'        THEN ARRAY['hospital']
                WHEN 'weekly_health_trend'        THEN ARRAY['patient']
                WHEN 'insurance_eligibility_report'        THEN ARRAY['patient']--
                WHEN 'doctor_patient_panel_summary'        THEN ARRAY['doctor']--
                WHEN 'hospital_patient_intake_report'        THEN ARRAY['hospital']--
                WHEN 'weekly_wearable_connectivity_audit'        THEN ARRAY['hospital','doctor']--
                WHEN 'insurance_coverage_confirmation'        THEN ARRAY['hospital','patient']--
                WHEN 'patient_care_physician_metrics'        THEN ARRAY['hospital']--
                ELSE ARRAY['general']
            END
        )
        ORDER BY sr.created_at DESC
    ) INTO v_result
    FROM system_reports sr
    WHERE
        sr.report_type IN (
            'daily_vitals_summary',
            'emergency_alert_report',
            'chatbot_session_summary',
            'care_plan_acknowledgement_report',
            'lab_result_notification',
            'insurance_claim_status_report',
            'doctor_emergency_case_log',
            'hospital_daily_operations_report',
            'hospital_emergency_log',
            'doctor_activity_audit_log', --
            'weekly_health_trend', 
            'insurance_eligibility_report', 
            'doctor_patient_panel_summary',
            'hospital_patient_intake_report', 
            'weekly_wearable_connectivity_audit', 
            'insurance_coverage_confirmation', 
            'patient_care_physician_metrics'
        )
        AND (p_recipient_id   IS NULL OR sr.recipient_id   = p_recipient_id)
        AND (p_recipient_role IS NULL OR sr.recipient_role = p_recipient_role)
        AND (p_report_type    IS NULL OR sr.report_type    = p_report_type);

    RETURN COALESCE(v_result, '[]'::json);
END;
$function$;