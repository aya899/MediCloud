-- =============================================================================
-- Constraints for: public.patient_relatives
-- =============================================================================

ALTER TABLE public.patient_relatives
    ADD CONSTRAINT patient_relatives_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE CASCADE;

ALTER TABLE public.patient_relatives
    ADD CONSTRAINT patient_relatives_pkey PRIMARY KEY (id);