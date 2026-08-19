-- =============================================================================
-- Sequence: public.health_articles_article_id_seq
-- =============================================================================

CREATE SEQUENCE IF NOT EXISTS public.health_articles_article_id_seq
    START WITH 1
    INCREMENT BY 1
    MINVALUE 1
    MAXVALUE 2147483647
    CACHE 1
    NO CYCLE;

ALTER SEQUENCE public.health_articles_article_id_seq OWNED BY health_articles.article_id;