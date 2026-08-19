-- =============================================================================
-- Indexes for: public.alert_notification_log
-- =============================================================================

CREATE INDEX idx_anl_alert_id_status_created ON public.alert_notification_log USING btree (alert_id, status, created_at DESC);