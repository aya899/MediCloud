-- =============================================================================
-- Indexes for: realtime.messages_2026_06_29
-- =============================================================================

CREATE INDEX messages_2026_06_29_inserted_at_topic_idx ON realtime.messages_2026_06_29 USING btree (inserted_at DESC, topic) WHERE ((extension = 'broadcast'::text) AND (private IS TRUE));