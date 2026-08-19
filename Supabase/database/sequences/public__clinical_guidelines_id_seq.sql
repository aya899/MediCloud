-- =============================================================================
-- Sequence: public.clinical_guidelines_id_seq
-- =============================================================================

CREATE SEQUENCE IF NOT EXISTS public.clinical_guidelines_id_seq
    START WITH 1
    INCREMENT BY 1
    MINVALUE 1
    MAXVALUE 2147483647
    CACHE 1
    NO CYCLE;

ALTER SEQUENCE public.clinical_guidelines_id_seq OWNED BY clinical_guidelines.id;