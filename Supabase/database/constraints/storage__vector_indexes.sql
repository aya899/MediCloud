-- =============================================================================
-- Constraints for: storage.vector_indexes
-- =============================================================================

ALTER TABLE storage.vector_indexes
    ADD CONSTRAINT vector_indexes_bucket_id_fkey FOREIGN KEY (bucket_id) REFERENCES storage.buckets_vectors(id);

ALTER TABLE storage.vector_indexes
    ADD CONSTRAINT vector_indexes_pkey PRIMARY KEY (id);