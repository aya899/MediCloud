-- =============================================================================
-- Constraints for: public.medical_diagnoses
-- =============================================================================

ALTER TABLE public.medical_diagnoses
    ADD CONSTRAINT medical_diagnoses_pkey PRIMARY KEY (diagnosis_id);

ALTER TABLE public.medical_diagnoses
    ADD CONSTRAINT medical_diagnoses_diagnosis_name_key UNIQUE (diagnosis_name);