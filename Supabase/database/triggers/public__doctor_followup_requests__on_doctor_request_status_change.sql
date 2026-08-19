-- =============================================================================
-- Trigger: on_doctor_request_status_change on public.doctor_followup_requests
-- =============================================================================

CREATE TRIGGER on_doctor_request_status_change AFTER UPDATE OF status ON doctor_followup_requests FOR EACH ROW EXECUTE FUNCTION on_doctor_approved();