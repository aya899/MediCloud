-- =============================================================================
-- Sequence: public.insurance_providers_id_seq
-- =============================================================================

CREATE SEQUENCE IF NOT EXISTS public.insurance_providers_id_seq
    START WITH 1
    INCREMENT BY 1
    MINVALUE 1
    MAXVALUE 2147483647
    CACHE 1
    NO CYCLE;

ALTER SEQUENCE public.insurance_providers_id_seq OWNED BY insurance_providers.id;