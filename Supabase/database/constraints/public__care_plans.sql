-- =============================================================================
-- Constraints for: public.care_plans
-- =============================================================================

ALTER TABLE public.care_plans
    ADD CONSTRAINT care_plans_doctor_id_fkey FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id) ON DELETE RESTRICT;

ALTER TABLE public.care_plans
    ADD CONSTRAINT care_plans_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE CASCADE;

ALTER TABLE public.care_plans
    ADD CONSTRAINT care_plans_pkey PRIMARY KEY (id);