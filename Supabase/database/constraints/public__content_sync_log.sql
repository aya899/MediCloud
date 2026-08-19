-- =============================================================================
-- Constraints for: public.content_sync_log
-- =============================================================================

ALTER TABLE public.content_sync_log
    ADD CONSTRAINT content_sync_log_action_check CHECK (action = ANY (ARRAY['created'::text, 'updated'::text, 'deleted'::text]));

ALTER TABLE public.content_sync_log
    ADD CONSTRAINT content_sync_log_content_type_check CHECK (content_type = ANY (ARRAY['article'::text, 'guideline'::text, 'benefit'::text]));

ALTER TABLE public.content_sync_log
    ADD CONSTRAINT content_sync_log_source_organization_check CHECK (source_organization = ANY (ARRAY['who'::text, 'ministry_of_health'::text, 'doctors_syndicate'::text, 'GAHI'::text]));

ALTER TABLE public.content_sync_log
    ADD CONSTRAINT content_sync_log_sync_status_check CHECK (sync_status = ANY (ARRAY['success'::text, 'pending'::text, 'faild'::text]));

ALTER TABLE public.content_sync_log
    ADD CONSTRAINT content_sync_log_pkey PRIMARY KEY (sync_id);