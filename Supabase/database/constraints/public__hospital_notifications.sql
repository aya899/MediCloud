-- =============================================================================
-- Constraints for: public.hospital_notifications
-- =============================================================================

ALTER TABLE public.hospital_notifications
    ADD CONSTRAINT hospital_notifications_hospital_id_fkey FOREIGN KEY (hospital_id) REFERENCES hospitals(hospital_id);

ALTER TABLE public.hospital_notifications
    ADD CONSTRAINT hospital_notifications_pkey PRIMARY KEY (id);