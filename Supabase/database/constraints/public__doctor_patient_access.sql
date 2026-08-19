-- =============================================================================
-- Constraints for: public.doctor_patient_access
-- =============================================================================

ALTER TABLE public.doctor_patient_access
    ADD CONSTRAINT doctor_patient_access_doctor_id_fkey FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id);

ALTER TABLE public.doctor_patient_access
    ADD CONSTRAINT doctor_patient_access_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES patients(id);

ALTER TABLE public.doctor_patient_access
    ADD CONSTRAINT doctor_patient_access_pkey PRIMARY KEY (id);