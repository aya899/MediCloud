-- =============================================================================
-- Constraints for: public.doctor_complaints
-- =============================================================================

ALTER TABLE public.doctor_complaints
    ADD CONSTRAINT doctor_complaints_com_doctor_id_fkey FOREIGN KEY (com_doctor_id) REFERENCES doctors(doctor_id) ON DELETE CASCADE;

ALTER TABLE public.doctor_complaints
    ADD CONSTRAINT doctor_complaints_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE CASCADE;

ALTER TABLE public.doctor_complaints
    ADD CONSTRAINT doctor_complaints_pkey PRIMARY KEY (id);