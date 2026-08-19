-- =============================================================================
-- Indexes for: realtime.subscription
-- =============================================================================

CREATE INDEX ix_realtime_subscription_entity ON realtime.subscription USING btree (entity);

CREATE UNIQUE INDEX subscription_subscription_id_entity_filters_action_filter_selec ON realtime.subscription USING btree (subscription_id, entity, filters, action_filter, COALESCE(selected_columns, '{}'::text[]));