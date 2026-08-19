-- =============================================================================
-- Indexes for: public.doctor_notifications
-- =============================================================================

CREATE INDEX idx_doctor_notifications_doctor ON public.doctor_notifications USING btree (doctor_id);

CREATE INDEX idx_doctor_notifications_unread ON public.doctor_notifications USING btree (doctor_id, is_read) WHERE (is_read = false);