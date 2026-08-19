-- =============================================================================
-- Table: public.hospitals
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.hospitals (
    hospital_id text NOT NULL,
    name text NOT NULL,
    address text,
    city text,
    phone text,
    email text,
    org_id integer DEFAULT 2,
    logo_url text,
    description text,
    location_url text,
    auth_id uuid,
    latitude double precision,
    longitude double precision
);