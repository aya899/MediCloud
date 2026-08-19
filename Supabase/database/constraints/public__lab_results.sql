-- =============================================================================
-- Constraints for: public.lab_results
-- =============================================================================

ALTER TABLE public.lab_results
    ADD CONSTRAINT lab_results_doctor_id_fkey FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id);

ALTER TABLE public.lab_results
    ADD CONSTRAINT lab_results_hospital_id_fkey FOREIGN KEY (hospital_id) REFERENCES hospitals(hospital_id);

ALTER TABLE public.lab_results
    ADD CONSTRAINT lab_results_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE CASCADE;

ALTER TABLE public.lab_results
    ADD CONSTRAINT lab_results_test_type_id_fkey FOREIGN KEY (test_type_id) REFERENCES lab_test_types(id);

ALTER TABLE public.lab_results
    ADD CONSTRAINT lab_results_pkey PRIMARY KEY (id);