-- =============================================================================
-- Table: public.wearable_devices
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.wearable_devices (
    device_id uuid DEFAULT gen_random_uuid() NOT NULL,
    patient_id uuid,
    device_name text NOT NULL,
    status device_status DEFAULT 'online'::device_status,
    manufacturer text,
    model_number text,
    firmware_version text,
    last_sync_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now(),
    battery_level integer,
    is_charging boolean,
    pairing_pin text,
    pin_expires_at timestamp with time zone,
    device_secret text
);