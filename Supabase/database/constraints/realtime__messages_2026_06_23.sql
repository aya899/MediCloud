-- =============================================================================
-- Constraints for: realtime.messages_2026_06_23
-- =============================================================================

ALTER TABLE realtime.messages_2026_06_23
    ADD CONSTRAINT messages_payload_exclusive CHECK (payload IS NULL OR binary_payload IS NULL);

ALTER TABLE realtime.messages_2026_06_23
    ADD CONSTRAINT messages_2026_06_23_pkey PRIMARY KEY (id, inserted_at);