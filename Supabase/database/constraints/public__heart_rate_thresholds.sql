-- =============================================================================
-- Constraints for: public.heart_rate_thresholds
-- =============================================================================

ALTER TABLE public.heart_rate_thresholds
    ADD CONSTRAINT heart_rate_thresholds_pkey PRIMARY KEY (id);

ALTER TABLE public.heart_rate_thresholds
    ADD CONSTRAINT heart_rate_thresholds_age_group_key UNIQUE (age_group);