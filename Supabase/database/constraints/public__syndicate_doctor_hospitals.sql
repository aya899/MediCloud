-- =============================================================================
-- Constraints for: public.syndicate_doctor_hospitals
-- =============================================================================

ALTER TABLE public.syndicate_doctor_hospitals
    ADD CONSTRAINT syndicate_doctor_hospitals_hospital_id_fkey FOREIGN KEY (hospital_id) REFERENCES hospitals(hospital_id);

ALTER TABLE public.syndicate_doctor_hospitals
    ADD CONSTRAINT syndicate_doctor_hospitals_syndicate_number_fkey FOREIGN KEY (syndicate_number) REFERENCES syndicate_doctors_list(syndicate_number) ON UPDATE CASCADE;

ALTER TABLE public.syndicate_doctor_hospitals
    ADD CONSTRAINT syndicate_doctor_hospitals_pkey PRIMARY KEY (syndicate_number, hospital_id);