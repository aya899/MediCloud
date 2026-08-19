-- =============================================================================
-- Indexes for: storage.s3_multipart_uploads
-- =============================================================================

CREATE INDEX idx_multipart_uploads_list ON storage.s3_multipart_uploads USING btree (bucket_id, key, created_at);