-- =============================================================================
-- Indexes for: realtime.messages_2026_06_28
-- =============================================================================

CREATE INDEX messages_2026_06_28_inserted_at_topic_idx ON realtime.messages_2026_06_28 USING btree (inserted_at DESC, topic) WHERE ((extension = 'broadcast'::text) AND (private IS TRUE));