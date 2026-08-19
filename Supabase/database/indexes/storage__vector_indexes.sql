-- =============================================================================
-- Indexes for: storage.vector_indexes
-- =============================================================================

CREATE UNIQUE INDEX vector_indexes_name_bucket_id_idx ON storage.vector_indexes USING btree (name, bucket_id);