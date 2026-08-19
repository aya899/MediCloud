-- =============================================================================
-- Constraints for: public.wearable_pairing_attempts
-- =============================================================================

ALTER TABLE public.wearable_pairing_attempts
    ADD CONSTRAINT wearable_pairing_attempts_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES auth.users(id) ON DELETE CASCADE;

ALTER TABLE public.wearable_pairing_attempts
    ADD CONSTRAINT wearable_pairing_attempts_pkey PRIMARY KEY (attempt_id);