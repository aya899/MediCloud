-- =============================================================================
-- Trigger: on_patient_profile_created on public.profiles
-- =============================================================================

CREATE TRIGGER on_patient_profile_created AFTER INSERT ON profiles FOR EACH ROW EXECUTE FUNCTION handle_patient_profile_created();