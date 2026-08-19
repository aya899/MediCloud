-- =============================================================================
-- Trigger: update_objects_updated_at on storage.objects
-- =============================================================================

CREATE TRIGGER update_objects_updated_at BEFORE UPDATE ON storage.objects FOR EACH ROW EXECUTE FUNCTION storage.update_updated_at_column();