-- =============================================================================
-- Trigger: protect_buckets_delete on storage.buckets
-- =============================================================================

CREATE TRIGGER protect_buckets_delete BEFORE DELETE ON storage.buckets FOR EACH STATEMENT EXECUTE FUNCTION storage.protect_delete();