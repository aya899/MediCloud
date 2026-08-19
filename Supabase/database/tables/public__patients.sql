-- =============================================================================
-- Table: public.patients
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.patients (
    id uuid NOT NULL,
    first_name text NOT NULL,
    last_name text NOT NULL,
    national_id text NOT NULL,
    mother_name text,
    gender gender_type,
    phone_number text,
    birth_date date,
    blood_type blood_group,
    height double precision,
    weight double precision,
    has_diabetes boolean DEFAULT false,
    has_hypertension boolean DEFAULT false,
    is_smoker boolean DEFAULT false,
    pin_expires_at timestamp with time zone,
    is_insurance_verified boolean DEFAULT true,
    assigned_hospital_id text,
    assigned_doctor_id uuid,
    created_at timestamp with time zone DEFAULT now(),
    pin_code text,
    insurance_provider_id integer DEFAULT 23,
    policy_number text,
    resting_bp_systolic integer,
    cholesterol_level integer,
    photo_url text,
    home_latitude double precision,
    home_longitude double precision,
    home_address text,
    location_updated_at timestamp with time zone
);