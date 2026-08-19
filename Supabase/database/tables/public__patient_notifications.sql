-- =============================================================================
-- Table: public.patient_notifications
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.patient_notifications (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    patient_id uuid,
    notification_type text NOT NULL,
    message text NOT NULL,
    is_read boolean DEFAULT false,
    created_at timestamp with time zone DEFAULT now()
);