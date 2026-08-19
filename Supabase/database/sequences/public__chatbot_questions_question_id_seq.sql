-- =============================================================================
-- Sequence: public.chatbot_questions_question_id_seq
-- =============================================================================

CREATE SEQUENCE IF NOT EXISTS public.chatbot_questions_question_id_seq
    START WITH 1
    INCREMENT BY 1
    MINVALUE 1
    MAXVALUE 2147483647
    CACHE 1
    NO CYCLE;

ALTER SEQUENCE public.chatbot_questions_question_id_seq OWNED BY chatbot_questions.question_id;