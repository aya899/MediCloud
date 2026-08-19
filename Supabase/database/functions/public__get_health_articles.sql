-- =============================================================================
-- Function: public.get_health_articles
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_health_articles(p_organization text DEFAULT NULL::text, p_category text DEFAULT NULL::text, p_limit integer DEFAULT 20, p_offset integer DEFAULT 0)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_result JSON;
    v_total  INT;
    v_role   TEXT;
BEGIN
    SELECT role::text INTO v_role
    FROM profiles
    WHERE id = auth.uid();

    SELECT count(*)::int INTO v_total
    FROM health_articles
    WHERE is_verified = true
      AND (p_organization IS NULL OR organization::text = p_organization)
      AND (p_category     IS NULL OR category            = p_category)
      AND (
          target_audience = 'both'
          OR (v_role = 'Patient'  AND target_audience = 'patient')
          OR (v_role = 'Doctor'   AND target_audience = 'doctor')
          OR (v_role = 'Hospital' AND target_audience IN ('doctor', 'both'))
      );

    SELECT COALESCE(json_agg(row_obj), '[]'::json)
    INTO v_result
    FROM (
        SELECT json_build_object(
            'article_id',      ha.article_id,
            'organization',    ha.organization,
            'title',           ha.title,
            'category',        ha.category,
            'content_url',     ha.content_url,
            'image_url',       ha.image_url,        -- ✦ added
            'published_at',    ha.published_at,     -- ✦ added
            'target_audience', ha.target_audience,
            'is_verified',     ha.is_verified,
            'created_at',      ha.created_at
        ) AS row_obj
        FROM health_articles ha
        WHERE ha.is_verified = true
          AND (p_organization IS NULL OR ha.organization::text = p_organization)
          AND (p_category     IS NULL OR ha.category            = p_category)
          AND (
              ha.target_audience = 'both'
              OR (v_role = 'Patient'  AND ha.target_audience = 'patient')
              OR (v_role = 'Doctor'   AND ha.target_audience = 'doctor')
              OR (v_role = 'Hospital' AND ha.target_audience IN ('doctor', 'both'))
          )
        ORDER BY ha.published_at DESC NULLS LAST, ha.created_at DESC  -- ✦ matches no-param ordering
        LIMIT  p_limit
        OFFSET p_offset
    ) sub;

    RETURN json_build_object(
        'success',  true,
        'articles', v_result,
        'total',    v_total,
        'filters',  json_build_object(
            'organization', p_organization,
            'category',     p_category,
            'limit',        p_limit,
            'offset',       p_offset
        )
    );
END;
$function$;