-- =============================================================================
-- Indexes for: public.ambulance_dispatches
-- =============================================================================

CREATE INDEX idx_ambulance_dispatches_phase ON public.ambulance_dispatches USING btree (phase);

CREATE INDEX idx_ambulance_dispatches_token ON public.ambulance_dispatches USING btree (tracking_token);

CREATE INDEX idx_ambulance_dispatches_visit ON public.ambulance_dispatches USING btree (visit_id);