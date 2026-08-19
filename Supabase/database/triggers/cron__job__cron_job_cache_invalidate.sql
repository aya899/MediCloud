-- =============================================================================
-- Trigger: cron_job_cache_invalidate on cron.job
-- =============================================================================

CREATE TRIGGER cron_job_cache_invalidate AFTER INSERT OR DELETE OR UPDATE OR TRUNCATE ON cron.job FOR EACH STATEMENT EXECUTE FUNCTION cron.job_cache_invalidate();