-- =============================================================================
-- RLS Policies for: public.chatbot_questions
-- =============================================================================

ALTER TABLE public.chatbot_questions ENABLE ROW LEVEL SECURITY;

CREATE POLICY anyone_can_read_questions
    ON public.chatbot_questions
    AS PERMISSIVE
    FOR SELECT
    TO authenticated
    USING (true);