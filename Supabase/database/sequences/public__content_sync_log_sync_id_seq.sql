-- =============================================================================
-- Sequence: public.content_sync_log_sync_id_seq
-- =============================================================================

CREATE SEQUENCE IF NOT EXISTS public.content_sync_log_sync_id_seq
    START WITH 1
    INCREMENT BY 1
    MINVALUE 1
    MAXVALUE 2147483647
    CACHE 1
    NO CYCLE;

ALTER SEQUENCE public.content_sync_log_sync_id_seq OWNED BY content_sync_log.sync_id;