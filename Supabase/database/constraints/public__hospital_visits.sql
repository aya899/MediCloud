-- =============================================================================
-- Constraints for: public.hospital_visits
-- =============================================================================

ALTER TABLE public.hospital_visits
    ADD CONSTRAINT hospital_visits_status_check CHECK (status = ANY (ARRAY['pending'::text, 'ambulance_dispatched'::text, 'arrived'::text, 'completed'::text, 'cancelled'::text, 'ambulance_en_route'::text, 'awaiting_patient_location'::text]));

ALTER TABLE public.hospital_visits
    ADD CONSTRAINT hospital_visits_doctor_id_fkey FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id);

ALTER TABLE public.hospital_visits
    ADD CONSTRAINT hospital_visits_hospital_id_fkey FOREIGN KEY (hospital_id) REFERENCES hospitals(hospital_id);

ALTER TABLE public.hospital_visits
    ADD CONSTRAINT hospital_visits_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES patients(id);

ALTER TABLE public.hospital_visits
    ADD CONSTRAINT hospital_visits_session_id_fkey FOREIGN KEY (session_id) REFERENCES diagnostic_sessions(session_id);

ALTER TABLE public.hospital_visits
    ADD CONSTRAINT hospital_visits_trigger_reading_id_fkey FOREIGN KEY (trigger_reading_id) REFERENCES heart_health_readings(id);

ALTER TABLE public.hospital_visits
    ADD CONSTRAINT hospital_visits_pkey PRIMARY KEY (visit_id);