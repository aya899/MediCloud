-- =============================================================================
-- Constraints for: public.alert_notification_log
-- =============================================================================

ALTER TABLE public.alert_notification_log
    ADD CONSTRAINT alert_notification_log_alert_id_fkey FOREIGN KEY (alert_id) REFERENCES emergency_alerts(alert_id) ON DELETE SET NULL;

ALTER TABLE public.alert_notification_log
    ADD CONSTRAINT alert_notification_log_pkey PRIMARY KEY (log_id);