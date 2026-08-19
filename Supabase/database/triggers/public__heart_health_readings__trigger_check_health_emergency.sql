-- =============================================================================
-- Trigger: trigger_check_health_emergency on public.heart_health_readings
-- =============================================================================

CREATE TRIGGER trigger_check_health_emergency AFTER INSERT ON heart_health_readings FOR EACH ROW EXECUTE FUNCTION check_health_reading_emergency();
ALTER TABLE public.heart_health_readings DISABLE TRIGGER trigger_check_health_emergency;