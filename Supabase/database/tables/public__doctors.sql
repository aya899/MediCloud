-- =============================================================================
-- Table: public.doctors
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.doctors (
    doctor_id uuid NOT NULL,
    first_name text NOT NULL,
    last_name text NOT NULL,
    syndicate_number text NOT NULL,
    hospital_id text,
    gender gender_type,
    birth_date date,
    phone_number text,
    created_at timestamp with time zone DEFAULT now(),
    status text DEFAULT 'pending'::text,
    photo_url text,
    bio text,
    working_days text DEFAULT 'Sunday - Thursday'::text,
    working_hours_start time without time zone DEFAULT '09:00:00'::time without time zone,
    working_hours_end time without time zone DEFAULT '16:00:00'::time without time zone
);