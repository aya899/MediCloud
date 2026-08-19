-- =============================================================================
-- Table: public.alert_notification_log
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.alert_notification_log (
    log_id uuid DEFAULT gen_random_uuid() NOT NULL,
    alert_id uuid,
    recipient_type text NOT NULL,
    recipient_name text,
    recipient_phone text,
    recipient_email text,
    message text NOT NULL,
    status text DEFAULT 'pending'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now(),
    sent_at timestamp with time zone
);