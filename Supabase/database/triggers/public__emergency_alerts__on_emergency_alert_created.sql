-- =============================================================================
-- Trigger: on_emergency_alert_created on public.emergency_alerts
-- =============================================================================

CREATE TRIGGER on_emergency_alert_created AFTER INSERT ON emergency_alerts FOR EACH ROW EXECUTE FUNCTION notify_on_emergency_alert();