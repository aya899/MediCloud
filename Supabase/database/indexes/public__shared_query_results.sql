-- =============================================================================
-- Indexes for: public.shared_query_results
-- =============================================================================

CREATE INDEX idx_sqr_manager_id ON public.shared_query_results USING btree (manager_id);

CREATE INDEX idx_sqr_recipient ON public.shared_query_results USING btree (recipient_role, recipient_id);

CREATE INDEX idx_sqr_sent_at ON public.shared_query_results USING btree (sent_at DESC);

CREATE INDEX idx_sqr_unread ON public.shared_query_results USING btree (recipient_role, recipient_id) WHERE (is_read = false);