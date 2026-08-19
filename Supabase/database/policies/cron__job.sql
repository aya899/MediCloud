-- =============================================================================
-- RLS Policies for: cron.job
-- =============================================================================

ALTER TABLE cron.job ENABLE ROW LEVEL SECURITY;

CREATE POLICY cron_job_policy
    ON cron.job
    AS PERMISSIVE
    FOR ALL
    TO PUBLIC
    USING (username = CURRENT_USER);