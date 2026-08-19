-- =============================================================================
-- Indexes for: public.managers
-- =============================================================================

CREATE INDEX idx_managers_email ON public.managers USING btree (email);

CREATE INDEX idx_managers_is_active ON public.managers USING btree (is_active);