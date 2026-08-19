-- =============================================================================
-- Trigger: profile_user on auth.users
-- =============================================================================

CREATE TRIGGER profile_user AFTER INSERT ON auth.users FOR EACH ROW EXECUTE FUNCTION register_new_user();