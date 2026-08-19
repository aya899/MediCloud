-- =============================================================================
-- Indexes for: public.step_counts
-- =============================================================================

CREATE INDEX idx_step_counts_device_date ON public.step_counts USING btree (device_id, recorded_date);