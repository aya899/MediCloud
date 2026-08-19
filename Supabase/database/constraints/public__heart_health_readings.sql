-- =============================================================================
-- Constraints for: public.heart_health_readings
-- =============================================================================

ALTER TABLE public.heart_health_readings
    ADD CONSTRAINT heart_health_readings_device_id_fkey FOREIGN KEY (device_id) REFERENCES wearable_devices(device_id) ON DELETE CASCADE;

ALTER TABLE public.heart_health_readings
    ADD CONSTRAINT heart_health_readings_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE CASCADE;

ALTER TABLE public.heart_health_readings
    ADD CONSTRAINT heart_health_readings_pkey PRIMARY KEY (id);