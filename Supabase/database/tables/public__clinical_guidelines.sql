-- =============================================================================
-- Table: public.clinical_guidelines
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.clinical_guidelines (
    id integer NOT NULL,
    condition_name text,
    protocol_summary text,
    target_vitals text,
    organization text DEFAULT 'General Medical Authority'::text,
    created_at timestamp with time zone DEFAULT now(),
    title text,
    category text,
    content_url text,
    version text DEFAULT '1.0'::text,
    external_id text,
    source_api text,
    update_summary text,
    last_synced_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now(),
    target_audience text DEFAULT 'both'::text
);