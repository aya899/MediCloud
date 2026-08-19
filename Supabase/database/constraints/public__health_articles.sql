-- =============================================================================
-- Constraints for: public.health_articles
-- =============================================================================

ALTER TABLE public.health_articles
    ADD CONSTRAINT health_articles_target_audience_check CHECK (target_audience = ANY (ARRAY['doctor'::text, 'patient'::text, 'both'::text]));

ALTER TABLE public.health_articles
    ADD CONSTRAINT health_articles_pkey PRIMARY KEY (article_id);