-- =============================================================================
-- Table: public.session_responses
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.session_responses (
    response_id bigint NOT NULL,
    session_id uuid,
    question_id integer,
    answer boolean NOT NULL,
    created_at timestamp with time zone DEFAULT now()
);