-- =============================================================================
-- Trigger: tr_check_filters on realtime.subscription
-- =============================================================================

CREATE TRIGGER tr_check_filters BEFORE INSERT OR UPDATE ON realtime.subscription FOR EACH ROW EXECUTE FUNCTION realtime.subscription_check_filters();