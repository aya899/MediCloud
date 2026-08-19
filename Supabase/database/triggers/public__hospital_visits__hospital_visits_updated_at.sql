-- =============================================================================
-- Trigger: hospital_visits_updated_at on public.hospital_visits
-- =============================================================================

CREATE TRIGGER hospital_visits_updated_at BEFORE UPDATE ON hospital_visits FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();