-- =============================================================================
-- Constraints for: public.doctor_followup_requests
-- =============================================================================

ALTER TABLE public.doctor_followup_requests
    ADD CONSTRAINT doctor_followup_requests_status_check CHECK (status = ANY (ARRAY['pending'::text, 'approved'::text, 'rejected'::text, 'canceled'::text]));

ALTER TABLE public.doctor_followup_requests
    ADD CONSTRAINT doctor_followup_requests_doctor_id_fkey FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id);

ALTER TABLE public.doctor_followup_requests
    ADD CONSTRAINT doctor_followup_requests_hospital_id_fkey FOREIGN KEY (hospital_id) REFERENCES hospitals(hospital_id);

ALTER TABLE public.doctor_followup_requests
    ADD CONSTRAINT doctor_followup_requests_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE CASCADE;

ALTER TABLE public.doctor_followup_requests
    ADD CONSTRAINT doctor_followup_requests_pkey PRIMARY KEY (request_id);