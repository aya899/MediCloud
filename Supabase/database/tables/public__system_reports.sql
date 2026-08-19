-- =============================================================================
-- Table: public.system_reports
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.system_reports (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    generated_by text DEFAULT 'system'::text NOT NULL,
    recipient_role text NOT NULL,
    recipient_id text NOT NULL,
    report_type text NOT NULL,
    title text,
    file_url text NOT NULL,
    is_read boolean DEFAULT false NOT NULL,
    read_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);