-- =============================================================================
-- Constraints for: public.lab_test_types
-- =============================================================================

ALTER TABLE public.lab_test_types
    ADD CONSTRAINT lab_test_types_category_check CHECK (category = ANY (ARRAY['cardiac'::text, 'blood'::text, 'general'::text]));

ALTER TABLE public.lab_test_types
    ADD CONSTRAINT lab_test_types_pkey PRIMARY KEY (id);