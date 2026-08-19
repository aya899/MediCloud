-- =============================================================================
-- Sequence: net.http_request_queue_id_seq
-- =============================================================================

CREATE SEQUENCE IF NOT EXISTS net.http_request_queue_id_seq
    START WITH 1
    INCREMENT BY 1
    MINVALUE 1
    MAXVALUE 9223372036854775807
    CACHE 1
    NO CYCLE;

ALTER SEQUENCE net.http_request_queue_id_seq OWNED BY net.http_request_queue.id;