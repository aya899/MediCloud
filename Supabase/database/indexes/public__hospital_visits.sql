-- =============================================================================
-- Indexes for: public.hospital_visits
-- =============================================================================

CREATE INDEX idx_hospital_visits_doctor ON public.hospital_visits USING btree (doctor_id);

CREATE INDEX idx_hospital_visits_hospital_status ON public.hospital_visits USING btree (hospital_id, status);

CREATE INDEX idx_hospital_visits_patient ON public.hospital_visits USING btree (patient_id);