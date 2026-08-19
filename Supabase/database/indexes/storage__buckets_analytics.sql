-- =============================================================================
-- Indexes for: storage.buckets_analytics
-- =============================================================================

CREATE UNIQUE INDEX buckets_analytics_unique_name_idx ON storage.buckets_analytics USING btree (name) WHERE (deleted_at IS NULL);