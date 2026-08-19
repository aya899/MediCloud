-- =============================================================================
-- Table: public.heart_health_readings
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.heart_health_readings (
    id bigint NOT NULL,
    device_id uuid,
    patient_id uuid,
    heart_rate integer NOT NULL,
    blood_oxygen double precision,
    reading_status health_status DEFAULT 'normal'::health_status,
    created_at timestamp with time zone DEFAULT now(),
    is_acknowledged boolean DEFAULT false
);