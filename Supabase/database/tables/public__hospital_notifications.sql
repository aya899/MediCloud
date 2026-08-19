-- =============================================================================
-- Table: public.hospital_notifications
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.hospital_notifications (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    hospital_id text NOT NULL,
    notification_type text NOT NULL,
    title text,
    message text NOT NULL,
    is_read boolean DEFAULT false,
    created_at timestamp with time zone DEFAULT now()
);