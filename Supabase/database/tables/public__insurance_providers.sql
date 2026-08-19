-- =============================================================================
-- Table: public.insurance_providers
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.insurance_providers (
    id integer NOT NULL,
    name text NOT NULL,
    provider_code text,
    contact_email text,
    contact_phone text,
    address text,
    is_active boolean DEFAULT true,
    created_at timestamp with time zone DEFAULT now()
);