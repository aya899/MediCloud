-- =============================================================================
-- Sequence: cron.runid_seq
-- =============================================================================

CREATE SEQUENCE IF NOT EXISTS cron.runid_seq
    START WITH 1
    INCREMENT BY 1
    MINVALUE 1
    MAXVALUE 9223372036854775807
    CACHE 1
    NO CYCLE;