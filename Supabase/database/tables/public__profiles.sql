-- =============================================================================
-- Table: public.profiles
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.profiles (
    id uuid NOT NULL,
    email text NOT NULL,
    role user_role NOT NULL,
    created_at timestamp with time zone DEFAULT now()
);