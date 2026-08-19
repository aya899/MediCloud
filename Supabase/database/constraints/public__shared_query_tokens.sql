-- =============================================================================
-- Constraints for: public.shared_query_tokens
-- =============================================================================

ALTER TABLE public.shared_query_tokens
    ADD CONSTRAINT shared_query_tokens_generated_by_check CHECK (generated_by = ANY (ARRAY['manager'::text, 'recipient'::text]));

ALTER TABLE public.shared_query_tokens
    ADD CONSTRAINT shared_query_tokens_share_id_fkey FOREIGN KEY (share_id) REFERENCES shared_query_results(share_id) ON DELETE CASCADE;

ALTER TABLE public.shared_query_tokens
    ADD CONSTRAINT shared_query_tokens_pkey PRIMARY KEY (token_id);

ALTER TABLE public.shared_query_tokens
    ADD CONSTRAINT shared_query_tokens_token_hash_key UNIQUE (token_hash);