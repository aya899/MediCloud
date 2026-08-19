-- =============================================================================
-- Constraints for: public.hospital_join_requests
-- =============================================================================

ALTER TABLE public.hospital_join_requests
    ADD CONSTRAINT hospital_join_requests_status_check CHECK (status = ANY (ARRAY['pending'::text, 'approved'::text, 'rejected'::text, 'canceled'::text]));

ALTER TABLE public.hospital_join_requests
    ADD CONSTRAINT hospital_join_requests_hospital_id_fkey FOREIGN KEY (hospital_id) REFERENCES hospitals(hospital_id);

ALTER TABLE public.hospital_join_requests
    ADD CONSTRAINT hospital_join_requests_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE CASCADE;

ALTER TABLE public.hospital_join_requests
    ADD CONSTRAINT hospital_join_requests_pkey PRIMARY KEY (request_id);