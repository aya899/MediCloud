-- =============================================================================
-- Table: public.ambulance_dispatches
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.ambulance_dispatches (
    dispatch_id uuid DEFAULT gen_random_uuid() NOT NULL,
    visit_id uuid NOT NULL,
    patient_lat double precision NOT NULL,
    patient_lng double precision NOT NULL,
    hospital_lat double precision NOT NULL,
    hospital_lng double precision NOT NULL,
    current_lat double precision,
    current_lng double precision,
    speed double precision DEFAULT 0,
    heading double precision DEFAULT 0,
    eta_minutes double precision,
    distance_remaining_km double precision,
    phase text DEFAULT 'dispatched'::text NOT NULL,
    tracking_token text NOT NULL,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now(),
    expires_at timestamp with time zone DEFAULT (now() + '06:00:00'::interval)
);