-- =============================================================================
-- Constraints for: public.doctors
-- =============================================================================

ALTER TABLE public.doctors
    ADD CONSTRAINT doctors_status_check CHECK (status = ANY (ARRAY['pending'::text, 'approved'::text, 'active'::text]));

ALTER TABLE public.doctors
    ADD CONSTRAINT doctors_doctor_id_fkey FOREIGN KEY (doctor_id) REFERENCES profiles(id) ON DELETE CASCADE;

ALTER TABLE public.doctors
    ADD CONSTRAINT doctors_hospital_id_fkey FOREIGN KEY (hospital_id) REFERENCES hospitals(hospital_id);

ALTER TABLE public.doctors
    ADD CONSTRAINT doctors_syndicate_number_fkey FOREIGN KEY (syndicate_number) REFERENCES syndicate_doctors_list(syndicate_number) ON UPDATE CASCADE;

ALTER TABLE public.doctors
    ADD CONSTRAINT doctors_pkey PRIMARY KEY (doctor_id);

ALTER TABLE public.doctors
    ADD CONSTRAINT doctors_syndicate_number_key UNIQUE (syndicate_number);