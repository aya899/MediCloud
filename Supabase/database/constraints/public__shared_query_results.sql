-- =============================================================================
-- Constraints for: public.shared_query_results
-- =============================================================================

ALTER TABLE public.shared_query_results
    ADD CONSTRAINT shared_query_results_recipient_role_check CHECK (recipient_role = ANY (ARRAY['patient'::text, 'doctor'::text, 'hospital'::text]));

ALTER TABLE public.shared_query_results
    ADD CONSTRAINT shared_query_results_manager_id_fkey FOREIGN KEY (manager_id) REFERENCES managers(manager_id) ON DELETE CASCADE;

ALTER TABLE public.shared_query_results
    ADD CONSTRAINT shared_query_results_pkey PRIMARY KEY (share_id);