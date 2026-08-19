-- =============================================================================
-- Table: public.managers
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.managers (
    manager_id uuid NOT NULL,
    full_name text NOT NULL,
    email text NOT NULL,
    phone text,
    organization text,
    photo_url text,
    bio text,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);