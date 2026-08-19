-- =============================================================================
-- Constraints for: public.session_responses
-- =============================================================================

ALTER TABLE public.session_responses
    ADD CONSTRAINT session_responses_question_id_fkey FOREIGN KEY (question_id) REFERENCES chatbot_questions(question_id);

ALTER TABLE public.session_responses
    ADD CONSTRAINT session_responses_session_id_fkey FOREIGN KEY (session_id) REFERENCES diagnostic_sessions(session_id) ON DELETE CASCADE;

ALTER TABLE public.session_responses
    ADD CONSTRAINT session_responses_pkey PRIMARY KEY (response_id);