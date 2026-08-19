-- =============================================================================
-- Constraints for: auth.saml_providers
-- =============================================================================

ALTER TABLE auth.saml_providers
    ADD CONSTRAINT entity_id not empty CHECK (char_length(entity_id) > 0);

ALTER TABLE auth.saml_providers
    ADD CONSTRAINT metadata_url not empty CHECK (metadata_url = NULL::text OR char_length(metadata_url) > 0);

ALTER TABLE auth.saml_providers
    ADD CONSTRAINT metadata_xml not empty CHECK (char_length(metadata_xml) > 0);

ALTER TABLE auth.saml_providers
    ADD CONSTRAINT saml_providers_sso_provider_id_fkey FOREIGN KEY (sso_provider_id) REFERENCES auth.sso_providers(id) ON DELETE CASCADE;

ALTER TABLE auth.saml_providers
    ADD CONSTRAINT saml_providers_pkey PRIMARY KEY (id);

ALTER TABLE auth.saml_providers
    ADD CONSTRAINT saml_providers_entity_id_key UNIQUE (entity_id);