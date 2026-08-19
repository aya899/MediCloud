-- =============================================================================
-- Indexes for: public.fall_events
-- =============================================================================

CREATE INDEX idx_fall_events_patient_time ON public.fall_events USING btree (patient_id, detected_at DESC);