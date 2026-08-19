-- =============================================================================
-- Trigger: protect_objects_delete on storage.objects
-- =============================================================================

CREATE TRIGGER protect_objects_delete BEFORE DELETE ON storage.objects FOR EACH STATEMENT EXECUTE FUNCTION storage.protect_delete();