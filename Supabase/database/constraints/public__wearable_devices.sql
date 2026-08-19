-- =============================================================================
-- Constraints for: public.wearable_devices
-- =============================================================================

ALTER TABLE public.wearable_devices
    ADD CONSTRAINT wearable_devices_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE CASCADE;

ALTER TABLE public.wearable_devices
    ADD CONSTRAINT wearable_devices_pkey PRIMARY KEY (device_id);