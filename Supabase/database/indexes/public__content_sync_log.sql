-- =============================================================================
-- Indexes for: public.content_sync_log
-- =============================================================================

CREATE INDEX idx_sync_log_date ON public.content_sync_log USING btree (synced_at DESC);

CREATE INDEX idx_sync_log_source ON public.content_sync_log USING btree (source_organization);