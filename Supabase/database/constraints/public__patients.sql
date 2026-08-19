-- =============================================================================
-- Constraints for: public.patients
-- =============================================================================

ALTER TABLE public.patients
    ADD CONSTRAINT patients_assigned_doctor_id_fkey FOREIGN KEY (assigned_doctor_id) REFERENCES doctors(doctor_id);

ALTER TABLE public.patients
    ADD CONSTRAINT patients_assigned_hospital_id_fkey FOREIGN KEY (assigned_hospital_id) REFERENCES hospitals(hospital_id);

ALTER TABLE public.patients
    ADD CONSTRAINT patients_id_fkey FOREIGN KEY (id) REFERENCES auth.users(id) ON DELETE CASCADE;

ALTER TABLE public.patients
    ADD CONSTRAINT patients_insurance_provider_id_fkey FOREIGN KEY (insurance_provider_id) REFERENCES insurance_providers(id);

ALTER TABLE public.patients
    ADD CONSTRAINT patients_pkey PRIMARY KEY (id);

ALTER TABLE public.patients
    ADD CONSTRAINT patients_national_id_key UNIQUE (national_id);