-- =============================================================================
-- Constraints for: realtime.subscription
-- =============================================================================

ALTER TABLE realtime.subscription
    ADD CONSTRAINT subscription_action_filter_check CHECK (action_filter = ANY (ARRAY['*'::text, 'INSERT'::text, 'UPDATE'::text, 'DELETE'::text]));

ALTER TABLE realtime.subscription
    ADD CONSTRAINT pk_subscription PRIMARY KEY (id);