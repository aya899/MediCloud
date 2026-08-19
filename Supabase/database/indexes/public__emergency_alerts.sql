-- =============================================================================
-- Indexes for: public.emergency_alerts
-- =============================================================================

CREATE INDEX idx_emergency_alerts_patient ON public.emergency_alerts USING btree (patient_id);

CREATE INDEX idx_emergency_alerts_unack ON public.emergency_alerts USING btree (patient_id, is_acknowledged) WHERE (is_acknowledged = false);