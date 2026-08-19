-- =============================================================================
-- Sequence: public.heart_health_readings_id_seq
-- =============================================================================

CREATE SEQUENCE IF NOT EXISTS public.heart_health_readings_id_seq
    START WITH 1
    INCREMENT BY 1
    MINVALUE 1
    MAXVALUE 9223372036854775807
    CACHE 1
    NO CYCLE;

ALTER SEQUENCE public.heart_health_readings_id_seq OWNED BY heart_health_readings.id;