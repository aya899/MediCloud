-- =============================================================================
-- Indexes for: public.system_reports
-- =============================================================================

CREATE INDEX idx_system_reports_created_at ON public.system_reports USING btree (created_at DESC);

CREATE INDEX idx_system_reports_recipient ON public.system_reports USING btree (recipient_role, recipient_id);

CREATE INDEX idx_system_reports_type ON public.system_reports USING btree (report_type);