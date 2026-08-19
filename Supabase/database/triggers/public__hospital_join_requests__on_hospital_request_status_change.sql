-- =============================================================================
-- Trigger: on_hospital_request_status_change on public.hospital_join_requests
-- =============================================================================

CREATE TRIGGER on_hospital_request_status_change AFTER UPDATE OF status ON hospital_join_requests FOR EACH ROW EXECUTE FUNCTION on_hospital_approved();