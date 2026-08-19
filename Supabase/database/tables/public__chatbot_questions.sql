-- =============================================================================
-- Table: public.chatbot_questions
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.chatbot_questions (
    question_id integer NOT NULL,
    category question_category NOT NULL,
    question_text text NOT NULL,
    is_gatekeeper boolean DEFAULT false,
    if_yes_next_id integer,
    if_no_next_id integer,
    trigger_diagnosis_id integer,
    statement_text text
);