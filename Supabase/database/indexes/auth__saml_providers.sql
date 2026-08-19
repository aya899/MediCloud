-- =============================================================================
-- Indexes for: auth.saml_providers
-- =============================================================================

CREATE INDEX saml_providers_sso_provider_id_idx ON auth.saml_providers USING btree (sso_provider_id);