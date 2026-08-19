-- =============================================================================
-- Constraints for: public.chatbot_questions
-- =============================================================================

ALTER TABLE public.chatbot_questions
    ADD CONSTRAINT chatbot_questions_trigger_diagnosis_id_fkey FOREIGN KEY (trigger_diagnosis_id) REFERENCES medical_diagnoses(diagnosis_id);

ALTER TABLE public.chatbot_questions
    ADD CONSTRAINT chatbot_questions_pkey PRIMARY KEY (question_id);