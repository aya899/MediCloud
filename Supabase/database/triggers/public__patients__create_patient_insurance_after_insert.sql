-- =============================================================================
-- Trigger: create_patient_insurance_after_insert on public.patients
-- =============================================================================

CREATE TRIGGER create_patient_insurance_after_insert AFTER INSERT ON patients FOR EACH ROW EXECUTE FUNCTION create_default_patient_insurance();