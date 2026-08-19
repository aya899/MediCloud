-- =============================================================================
-- Table: public.doctor_notifications
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.doctor_notifications (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    doctor_id uuid NOT NULL,
    notification_type text NOT NULL,
    title text NOT NULL,
    message text NOT NULL,
    reference_id integer,
    reference_url text,
    is_read boolean DEFAULT false,
    created_at timestamp with time zone DEFAULT now()
);