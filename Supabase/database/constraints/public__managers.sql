-- =============================================================================
-- Constraints for: public.managers
-- =============================================================================

ALTER TABLE public.managers
    ADD CONSTRAINT managers_manager_id_fkey FOREIGN KEY (manager_id) REFERENCES auth.users(id) ON DELETE CASCADE;

ALTER TABLE public.managers
    ADD CONSTRAINT managers_pkey PRIMARY KEY (manager_id);

ALTER TABLE public.managers
    ADD CONSTRAINT managers_email_key UNIQUE (email);