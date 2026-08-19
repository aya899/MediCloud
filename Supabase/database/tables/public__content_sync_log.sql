-- =============================================================================
-- Table: public.content_sync_log
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.content_sync_log (
    sync_id integer NOT NULL,
    source_organization text NOT NULL,
    content_type text NOT NULL,
    action text NOT NULL,
    content_id integer,
    external_reference_id text,
    sync_status text DEFAULT 'success'::text,
    error_messag text,
    synced_at timestamp with time zone DEFAULT now()
);