-- =============================================================================
-- Constraints for: public.doctor_notifications
-- =============================================================================

ALTER TABLE public.doctor_notifications
    ADD CONSTRAINT doctor_notifications_doctor_id_fkey FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id) ON DELETE CASCADE;

ALTER TABLE public.doctor_notifications
    ADD CONSTRAINT doctor_notifications_pkey PRIMARY KEY (id);