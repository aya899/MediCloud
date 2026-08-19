-- =============================================================================
-- Sequence: public.doctor_complaints_id_seq
-- =============================================================================

CREATE SEQUENCE IF NOT EXISTS public.doctor_complaints_id_seq
    START WITH 1
    INCREMENT BY 1
    MINVALUE 1
    MAXVALUE 2147483647
    CACHE 1
    NO CYCLE;

ALTER SEQUENCE public.doctor_complaints_id_seq OWNED BY doctor_complaints.id;