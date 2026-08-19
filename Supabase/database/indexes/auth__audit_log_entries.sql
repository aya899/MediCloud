-- =============================================================================
-- Indexes for: auth.audit_log_entries
-- =============================================================================

CREATE INDEX audit_logs_instance_id_idx ON auth.audit_log_entries USING btree (instance_id);