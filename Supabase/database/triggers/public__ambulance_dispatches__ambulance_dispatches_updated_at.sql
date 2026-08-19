-- =============================================================================
-- Trigger: ambulance_dispatches_updated_at on public.ambulance_dispatches
-- =============================================================================

CREATE TRIGGER ambulance_dispatches_updated_at BEFORE UPDATE ON ambulance_dispatches FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();