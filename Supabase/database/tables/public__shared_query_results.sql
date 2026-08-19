-- =============================================================================
-- Table: public.shared_query_results
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.shared_query_results (
    share_id uuid DEFAULT gen_random_uuid() NOT NULL,
    manager_id uuid NOT NULL,
    query_code text NOT NULL,
    query_title text NOT NULL,
    query_payload jsonb NOT NULL,
    parameters jsonb,
    recipient_role text NOT NULL,
    recipient_id text NOT NULL,
    message text,
    is_read boolean DEFAULT false NOT NULL,
    read_at timestamp with time zone,
    sent_at timestamp with time zone DEFAULT now() NOT NULL
);