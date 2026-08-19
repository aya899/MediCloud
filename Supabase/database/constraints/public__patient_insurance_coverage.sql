-- =============================================================================
-- Constraints for: public.patient_insurance_coverage
-- =============================================================================

ALTER TABLE public.patient_insurance_coverage
    ADD CONSTRAINT patient_insurance_coverage_employment_category_check CHECK (employment_category = ANY (ARRAY['government_employee'::text, 'public_sector'::text, 'private_sector'::text, 'student'::text, 'pensioner'::text, 'self_employed'::text, 'unemployed'::text]));

ALTER TABLE public.patient_insurance_coverage
    ADD CONSTRAINT patient_insurance_coverage_plan_type_check CHECK (plan_type = ANY (ARRAY['basic'::text, 'standard'::text, 'comprehensive'::text]));

ALTER TABLE public.patient_insurance_coverage
    ADD CONSTRAINT patient_insurance_coverage_subscriber_type_check CHECK (subscriber_type = ANY (ARRAY['primary'::text, 'spouse'::text, 'child'::text, 'parent'::text]));

ALTER TABLE public.patient_insurance_coverage
    ADD CONSTRAINT patient_insurance_coverage_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE CASCADE;

ALTER TABLE public.patient_insurance_coverage
    ADD CONSTRAINT patient_insurance_coverage_primary_subscriber_id_fkey FOREIGN KEY (primary_subscriber_id) REFERENCES patients(id);

ALTER TABLE public.patient_insurance_coverage
    ADD CONSTRAINT patient_insurance_coverage_provider_id_fkey FOREIGN KEY (provider_id) REFERENCES insurance_providers(id);

ALTER TABLE public.patient_insurance_coverage
    ADD CONSTRAINT patient_insurance_coverage_pkey PRIMARY KEY (coverage_id);

ALTER TABLE public.patient_insurance_coverage
    ADD CONSTRAINT patient_insurance_coverage_insurance_number_key UNIQUE (insurance_number);

ALTER TABLE public.patient_insurance_coverage
    ADD CONSTRAINT patient_insurance_coverage_patient_id_key UNIQUE (patient_id);

ALTER TABLE public.patient_insurance_coverage
    ADD CONSTRAINT unique_patient_insurance UNIQUE (patient_id);