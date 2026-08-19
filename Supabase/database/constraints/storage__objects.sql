-- =============================================================================
-- Constraints for: storage.objects
-- =============================================================================

ALTER TABLE storage.objects
    ADD CONSTRAINT objects_bucketId_fkey FOREIGN KEY (bucket_id) REFERENCES storage.buckets(id);

ALTER TABLE storage.objects
    ADD CONSTRAINT objects_pkey PRIMARY KEY (id);