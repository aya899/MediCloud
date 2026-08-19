-- =============================================================================
-- Constraints for: public.pin_attempt_logs
-- =============================================================================

ALTER TABLE public.pin_attempt_logs
    ADD CONSTRAINT pin_attempt_logs_doctor_id_fkey FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id);

ALTER TABLE public.pin_attempt_logs
    ADD CONSTRAINT pin_attempt_logs_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES patients(id);

ALTER TABLE public.pin_attempt_logs
    ADD CONSTRAINT pin_attempt_logs_pkey PRIMARY KEY (id);