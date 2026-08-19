-- =============================================================================
-- Table: public.hospital_join_requests
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.hospital_join_requests (
    request_id uuid DEFAULT gen_random_uuid() NOT NULL,
    patient_id uuid NOT NULL,
    hospital_id text NOT NULL,
    status text DEFAULT 'pending'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now(),
    reviewed_at timestamp with time zone
);