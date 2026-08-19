-- =============================================================================
-- RLS Policies for: cron.job_run_details
-- =============================================================================

ALTER TABLE cron.job_run_details ENABLE ROW LEVEL SECURITY;

CREATE POLICY cron_job_run_details_policy
    ON cron.job_run_details
    AS PERMISSIVE
    FOR ALL
    TO PUBLIC
    USING (username = CURRENT_USER);