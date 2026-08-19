-- =============================================================================
-- Trigger: notify_emergency_edge_function on public.diagnostic_sessions
-- =============================================================================

CREATE TRIGGER notify_emergency_edge_function AFTER UPDATE OF status ON diagnostic_sessions FOR EACH ROW WHEN (new.status = 'emergency_stop'::session_status) EXECUTE FUNCTION notify_emergency_edge_function();