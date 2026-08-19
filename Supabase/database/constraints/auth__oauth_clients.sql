-- =============================================================================
-- Constraints for: auth.oauth_clients
-- =============================================================================

ALTER TABLE auth.oauth_clients
    ADD CONSTRAINT oauth_clients_client_name_length CHECK (char_length(client_name) <= 1024);

ALTER TABLE auth.oauth_clients
    ADD CONSTRAINT oauth_clients_client_uri_length CHECK (char_length(client_uri) <= 2048);

ALTER TABLE auth.oauth_clients
    ADD CONSTRAINT oauth_clients_logo_uri_length CHECK (char_length(logo_uri) <= 2048);

ALTER TABLE auth.oauth_clients
    ADD CONSTRAINT oauth_clients_token_endpoint_auth_method_check CHECK (token_endpoint_auth_method = ANY (ARRAY['client_secret_basic'::text, 'client_secret_post'::text, 'none'::text]));

ALTER TABLE auth.oauth_clients
    ADD CONSTRAINT oauth_clients_pkey PRIMARY KEY (id);