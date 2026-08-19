-- =============================================================================
-- Constraints for: public.system_reports
-- =============================================================================

ALTER TABLE public.system_reports
    ADD CONSTRAINT system_reports_recipient_role_check CHECK (recipient_role = ANY (ARRAY['patient'::text, 'doctor'::text, 'hospital'::text]));

ALTER TABLE public.system_reports
    ADD CONSTRAINT system_reports_report_type_check CHECK (report_type = ANY (ARRAY['daily_vitals_summary'::text, 'weekly_health_trend'::text, 'emergency_alert_report'::text, 'chatbot_session_summary'::text, 'care_plan_acknowledgement_report'::text, 'lab_result_notification'::text, 'insurance_eligibility_report'::text, 'insurance_claim_status_report'::text, 'relative_daily_health_bulletin'::text, 'doctor_patient_panel_summary'::text, 'doctor_emergency_case_log'::text, 'doctor_activity_audit_log'::text, 'doctor_lab_result_review'::text, 'hospital_daily_operations_report'::text, 'hospital_emergency_log'::text, 'hospital_insurance_claims_report'::text, 'hospital_patient_intake_report'::text, 'anonymized_epidemiological_report'::text, 'wearable_device_health_report'::text, 'cardiovascular_disease_statistics'::text, 'weekly_wearable_connectivity_audit'::text, 'physician_clinical_performance'::text, 'insurance_coverage_confirmation'::text, 'patient_care_physician_metrics'::text]));

ALTER TABLE public.system_reports
    ADD CONSTRAINT system_reports_pkey PRIMARY KEY (id);