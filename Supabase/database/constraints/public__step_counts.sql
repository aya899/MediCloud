-- =============================================================================
-- Constraints for: public.step_counts
-- =============================================================================

ALTER TABLE public.step_counts
    ADD CONSTRAINT step_counts_pkey PRIMARY KEY (id);

ALTER TABLE public.step_counts
    ADD CONSTRAINT step_counts_device_id_recorded_date_key UNIQUE (device_id, recorded_date);