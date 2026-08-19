-- =============================================================================
-- Indexes for: public.wearable_pairing_attempts
-- =============================================================================

CREATE INDEX idx_wearable_pairing_attempts_patient_time ON public.wearable_pairing_attempts USING btree (patient_id, attempted_at DESC) WHERE (was_successful = false);