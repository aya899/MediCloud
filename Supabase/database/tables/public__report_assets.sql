-- =============================================================================
-- Table: public.report_assets
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.report_assets (
    key text NOT NULL,
    value text NOT NULL,
    created_at timestamp with time zone DEFAULT now()
);