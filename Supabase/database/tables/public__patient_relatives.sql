-- =============================================================================
-- Table: public.patient_relatives
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.patient_relatives (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    patient_id uuid,
    relative_name text NOT NULL,
    relationship_to_patient text NOT NULL,
    relative_phone text NOT NULL,
    relative_email text,
    receive_emergency_alerts boolean DEFAULT true,
    receive_daily_updates boolean DEFAULT false,
    is_verified boolean DEFAULT false,
    created_at timestamp with time zone DEFAULT now()
);