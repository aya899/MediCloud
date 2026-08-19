-- =============================================================================
-- Constraints for: public.diagnostic_sessions
-- =============================================================================

ALTER TABLE public.diagnostic_sessions
    ADD CONSTRAINT diagnostic_sessions_trigger_source_check CHECK (trigger_source = ANY (ARRAY['manual'::text, 'wearable_warning'::text, 'wearable_critical'::text]));

ALTER TABLE public.diagnostic_sessions
    ADD CONSTRAINT diagnostic_sessions_final_diagnosis_id_fkey FOREIGN KEY (final_diagnosis_id) REFERENCES medical_diagnoses(diagnosis_id);

ALTER TABLE public.diagnostic_sessions
    ADD CONSTRAINT diagnostic_sessions_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE CASCADE;

ALTER TABLE public.diagnostic_sessions
    ADD CONSTRAINT diagnostic_sessions_trigger_reading_id_fkey FOREIGN KEY (trigger_reading_id) REFERENCES heart_health_readings(id);

ALTER TABLE public.diagnostic_sessions
    ADD CONSTRAINT diagnostic_sessions_pkey PRIMARY KEY (session_id);