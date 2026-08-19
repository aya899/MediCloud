-- =============================================================================
-- Trigger: on_chat_severity_update on public.diagnostic_sessions
-- =============================================================================

CREATE TRIGGER on_chat_severity_update AFTER UPDATE OF overall_severity ON diagnostic_sessions FOR EACH ROW WHEN (old.overall_severity IS DISTINCT FROM new.overall_severity) EXECUTE FUNCTION handle_manual_chat_severity();