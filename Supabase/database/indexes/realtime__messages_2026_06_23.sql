-- =============================================================================
-- Indexes for: realtime.messages_2026_06_23
-- =============================================================================

CREATE INDEX messages_2026_06_23_inserted_at_topic_idx ON realtime.messages_2026_06_23 USING btree (inserted_at DESC, topic) WHERE ((extension = 'broadcast'::text) AND (private IS TRUE));