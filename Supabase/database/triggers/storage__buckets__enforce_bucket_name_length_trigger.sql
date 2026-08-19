-- =============================================================================
-- Trigger: enforce_bucket_name_length_trigger on storage.buckets
-- =============================================================================

CREATE TRIGGER enforce_bucket_name_length_trigger BEFORE INSERT OR UPDATE OF name ON storage.buckets FOR EACH ROW EXECUTE FUNCTION storage.enforce_bucket_name_length();