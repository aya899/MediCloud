-- =============================================================================
-- Constraints for: realtime.messages
-- =============================================================================

ALTER TABLE realtime.messages
    ADD CONSTRAINT messages_payload_exclusive CHECK (payload IS NULL OR binary_payload IS NULL) NOT VALID;

ALTER TABLE realtime.messages
    ADD CONSTRAINT messages_pkey PRIMARY KEY (id, inserted_at);