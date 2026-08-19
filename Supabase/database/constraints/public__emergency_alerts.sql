-- =============================================================================
-- Constraints for: public.emergency_alerts
-- =============================================================================

ALTER TABLE public.emergency_alerts
    ADD CONSTRAINT emergency_alerts_acknowledged_by_check CHECK (acknowledged_by = ANY (ARRAY['patient'::text, 'doctor'::text, 'relative'::text, 'hospital'::text]));

ALTER TABLE public.emergency_alerts
    ADD CONSTRAINT emergency_alerts_severity_check CHECK (severity = ANY (ARRAY['warning'::text, 'critical'::text]));

ALTER TABLE public.emergency_alerts
    ADD CONSTRAINT emergency_alerts_device_id_fkey FOREIGN KEY (device_id) REFERENCES wearable_devices(device_id);

ALTER TABLE public.emergency_alerts
    ADD CONSTRAINT emergency_alerts_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE CASCADE;

ALTER TABLE public.emergency_alerts
    ADD CONSTRAINT emergency_alerts_pkey PRIMARY KEY (alert_id);