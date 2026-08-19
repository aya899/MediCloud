-- =============================================================================
-- Constraints for: public.medical_report_requests
-- =============================================================================

ALTER TABLE public.medical_report_requests
    ADD CONSTRAINT medical_report_requests_requester_type_check CHECK (requester_type = ANY (ARRAY['patient'::text, 'doctor'::text]));

ALTER TABLE public.medical_report_requests
    ADD CONSTRAINT medical_report_requests_doctor_id_fkey FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id) ON DELETE CASCADE;

ALTER TABLE public.medical_report_requests
    ADD CONSTRAINT medical_report_requests_hospital_id_fkey FOREIGN KEY (hospital_id) REFERENCES hospitals(hospital_id);

ALTER TABLE public.medical_report_requests
    ADD CONSTRAINT medical_report_requests_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES patients(id);

ALTER TABLE public.medical_report_requests
    ADD CONSTRAINT medical_report_requests_pkey PRIMARY KEY (request_id);