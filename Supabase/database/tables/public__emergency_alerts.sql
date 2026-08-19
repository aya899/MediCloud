-- =============================================================================
-- Table: public.emergency_alerts
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.emergency_alerts (
    alert_id uuid DEFAULT gen_random_uuid() NOT NULL,
    patient_id uuid NOT NULL,
    device_id uuid,
    alert_type text NOT NULL,
    severity text NOT NULL,
    trigger_value jsonb,
    message text NOT NULL,
    is_acknowledged boolean DEFAULT false,
    acknowledged_by text,
    acknowledged_by_id uuid,
    acknowledged_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now(),
    acknowledged_by_name text
);