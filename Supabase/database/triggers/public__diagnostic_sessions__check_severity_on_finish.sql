-- =============================================================================
-- Trigger: check_severity_on_finish on public.diagnostic_sessions
-- =============================================================================

CREATE TRIGGER check_severity_on_finish AFTER UPDATE OF final_diagnosis_id ON diagnostic_sessions FOR EACH ROW WHEN (new.final_diagnosis_id IS NOT NULL) EXECUTE FUNCTION notify_emergency_edge_function();