-- =============================================================================
-- Indexes for: public.health_articles
-- =============================================================================

CREATE INDEX idx_health_articels_externel ON public.health_articles USING btree (external_id);

CREATE INDEX idx_health_articels_org ON public.health_articles USING btree (organization);