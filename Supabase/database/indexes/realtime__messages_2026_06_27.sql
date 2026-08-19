-- =============================================================================
-- Indexes for: realtime.messages_2026_06_27
-- =============================================================================

CREATE INDEX messages_2026_06_27_inserted_at_topic_idx ON realtime.messages_2026_06_27 USING btree (inserted_at DESC, topic) WHERE ((extension = 'broadcast'::text) AND (private IS TRUE));