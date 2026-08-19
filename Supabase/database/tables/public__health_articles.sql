-- =============================================================================
-- Table: public.health_articles
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.health_articles (
    article_id integer NOT NULL,
    organization organization_name NOT NULL,
    title text NOT NULL,
    content_url text,
    target_audience text,
    published_at timestamp with time zone DEFAULT now(),
    external_id text,
    source_api text DEFAULT 'manual'::text,
    last_synced_at timestamp with time zone,
    is_verified boolean DEFAULT true,
    category text,
    created_at timestamp with time zone DEFAULT now(),
    image_url text
);