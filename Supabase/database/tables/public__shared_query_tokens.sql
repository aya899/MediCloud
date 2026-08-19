-- =============================================================================
-- Table: public.shared_query_tokens
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.shared_query_tokens (
    token_id uuid DEFAULT gen_random_uuid() NOT NULL,
    share_id uuid NOT NULL,
    token_hash text NOT NULL,
    expires_at timestamp with time zone DEFAULT (now() + '00:30:00'::interval) NOT NULL,
    used_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    generated_by text
);