-- =============================================================================
-- Indexes for: public.wearable_devices
-- =============================================================================

CREATE INDEX idx_wearable_devices_online_sync ON public.wearable_devices USING btree (last_sync_at) WHERE (status = 'online'::device_status);

CREATE INDEX idx_wearable_devices_pin_expiry ON public.wearable_devices USING btree (pin_expires_at) WHERE ((status = 'offline'::device_status) AND (pairing_pin IS NOT NULL));

CREATE INDEX idx_wearable_devices_secret ON public.wearable_devices USING btree (device_id, device_secret) WHERE (device_secret IS NOT NULL);