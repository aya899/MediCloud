-- =============================================================================
-- Table: public.lab_test_types
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.lab_test_types (
    id integer NOT NULL,
    name text NOT NULL,
    unit text,
    category text,
    description text
);