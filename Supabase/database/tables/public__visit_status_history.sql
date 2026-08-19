-- =============================================================================
-- Table: public.visit_status_history
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.visit_status_history (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    visit_id uuid NOT NULL,
    old_status text,
    new_status text NOT NULL,
    changed_by_role text,
    changed_by_id text,
    notes text,
    created_at timestamp with time zone DEFAULT now()
);