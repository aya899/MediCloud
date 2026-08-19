-- =============================================================================
-- Constraints for: auth.custom_oauth_providers
-- =============================================================================

ALTER TABLE auth.custom_oauth_providers
    ADD CONSTRAINT custom_oauth_providers_authorization_url_https CHECK (authorization_url IS NULL OR authorization_url ~~ 'https://%'::text);

ALTER TABLE auth.custom_oauth_providers
    ADD CONSTRAINT custom_oauth_providers_authorization_url_length CHECK (authorization_url IS NULL OR char_length(authorization_url) <= 2048);

ALTER TABLE auth.custom_oauth_providers
    ADD CONSTRAINT custom_oauth_providers_client_id_length CHECK (char_length(client_id) >= 1 AND char_length(client_id) <= 512);

ALTER TABLE auth.custom_oauth_providers
    ADD CONSTRAINT custom_oauth_providers_discovery_url_length CHECK (discovery_url IS NULL OR char_length(discovery_url) <= 2048);

ALTER TABLE auth.custom_oauth_providers
    ADD CONSTRAINT custom_oauth_providers_identifier_format CHECK (identifier ~ '^[a-z0-9][a-z0-9:-]{0,48}[a-z0-9]$'::text);

ALTER TABLE auth.custom_oauth_providers
    ADD CONSTRAINT custom_oauth_providers_issuer_length CHECK (issuer IS NULL OR char_length(issuer) >= 1 AND char_length(issuer) <= 2048);

ALTER TABLE auth.custom_oauth_providers
    ADD CONSTRAINT custom_oauth_providers_jwks_uri_https CHECK (jwks_uri IS NULL OR jwks_uri ~~ 'https://%'::text);

ALTER TABLE auth.custom_oauth_providers
    ADD CONSTRAINT custom_oauth_providers_jwks_uri_length CHECK (jwks_uri IS NULL OR char_length(jwks_uri) <= 2048);

ALTER TABLE auth.custom_oauth_providers
    ADD CONSTRAINT custom_oauth_providers_name_length CHECK (char_length(name) >= 1 AND char_length(name) <= 100);

ALTER TABLE auth.custom_oauth_providers
    ADD CONSTRAINT custom_oauth_providers_oauth2_requires_endpoints CHECK (provider_type <> 'oauth2'::text OR authorization_url IS NOT NULL AND token_url IS NOT NULL AND userinfo_url IS NOT NULL);

ALTER TABLE auth.custom_oauth_providers
    ADD CONSTRAINT custom_oauth_providers_oidc_discovery_url_https CHECK (provider_type <> 'oidc'::text OR discovery_url IS NULL OR discovery_url ~~ 'https://%'::text);

ALTER TABLE auth.custom_oauth_providers
    ADD CONSTRAINT custom_oauth_providers_oidc_issuer_https CHECK (provider_type <> 'oidc'::text OR issuer IS NULL OR issuer ~~ 'https://%'::text);

ALTER TABLE auth.custom_oauth_providers
    ADD CONSTRAINT custom_oauth_providers_oidc_requires_issuer CHECK (provider_type <> 'oidc'::text OR issuer IS NOT NULL);

ALTER TABLE auth.custom_oauth_providers
    ADD CONSTRAINT custom_oauth_providers_provider_type_check CHECK (provider_type = ANY (ARRAY['oauth2'::text, 'oidc'::text]));

ALTER TABLE auth.custom_oauth_providers
    ADD CONSTRAINT custom_oauth_providers_token_url_https CHECK (token_url IS NULL OR token_url ~~ 'https://%'::text);

ALTER TABLE auth.custom_oauth_providers
    ADD CONSTRAINT custom_oauth_providers_token_url_length CHECK (token_url IS NULL OR char_length(token_url) <= 2048);

ALTER TABLE auth.custom_oauth_providers
    ADD CONSTRAINT custom_oauth_providers_userinfo_url_https CHECK (userinfo_url IS NULL OR userinfo_url ~~ 'https://%'::text);

ALTER TABLE auth.custom_oauth_providers
    ADD CONSTRAINT custom_oauth_providers_userinfo_url_length CHECK (userinfo_url IS NULL OR char_length(userinfo_url) <= 2048);

ALTER TABLE auth.custom_oauth_providers
    ADD CONSTRAINT custom_oauth_providers_pkey PRIMARY KEY (id);

ALTER TABLE auth.custom_oauth_providers
    ADD CONSTRAINT custom_oauth_providers_identifier_key UNIQUE (identifier);