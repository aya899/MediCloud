-- =============================================================================
-- Sequence: public.medical_report_requests_request_id_seq
-- =============================================================================

CREATE SEQUENCE IF NOT EXISTS public.medical_report_requests_request_id_seq
    START WITH 1
    INCREMENT BY 1
    MINVALUE 1
    MAXVALUE 2147483647
    CACHE 1
    NO CYCLE;

ALTER SEQUENCE public.medical_report_requests_request_id_seq OWNED BY medical_report_requests.request_id;