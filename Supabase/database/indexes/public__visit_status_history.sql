-- =============================================================================
-- Indexes for: public.visit_status_history
-- =============================================================================

CREATE INDEX idx_visit_status_history_visit ON public.visit_status_history USING btree (visit_id);