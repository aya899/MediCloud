-- =============================================================================
-- Sequence: public.session_responses_response_id_seq
-- =============================================================================

CREATE SEQUENCE IF NOT EXISTS public.session_responses_response_id_seq
    START WITH 1
    INCREMENT BY 1
    MINVALUE 1
    MAXVALUE 9223372036854775807
    CACHE 1
    NO CYCLE;

ALTER SEQUENCE public.session_responses_response_id_seq OWNED BY session_responses.response_id;