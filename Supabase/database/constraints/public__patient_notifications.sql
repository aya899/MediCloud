-- =============================================================================
-- Constraints for: public.patient_notifications
-- =============================================================================

ALTER TABLE public.patient_notifications
    ADD CONSTRAINT patient_notifications_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE CASCADE;

ALTER TABLE public.patient_notifications
    ADD CONSTRAINT patient_notifications_pkey PRIMARY KEY (id);