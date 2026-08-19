-- =============================================================================
-- Constraints for: auth.sso_domains
-- =============================================================================

ALTER TABLE auth.sso_domains
    ADD CONSTRAINT domain not empty CHECK (char_length(domain) > 0);

ALTER TABLE auth.sso_domains
    ADD CONSTRAINT sso_domains_sso_provider_id_fkey FOREIGN KEY (sso_provider_id) REFERENCES auth.sso_providers(id) ON DELETE CASCADE;

ALTER TABLE auth.sso_domains
    ADD CONSTRAINT sso_domains_pkey PRIMARY KEY (id);