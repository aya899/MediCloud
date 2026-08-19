-- =============================================================================
-- Indexes for: public.shared_query_tokens
-- =============================================================================

CREATE INDEX idx_sqt_share_id ON public.shared_query_tokens USING btree (share_id);

CREATE INDEX idx_sqt_token_hash ON public.shared_query_tokens USING btree (token_hash);