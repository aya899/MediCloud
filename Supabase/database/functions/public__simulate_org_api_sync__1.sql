-- =============================================================================
-- Function: public.simulate_org_api_sync
-- =============================================================================

CREATE OR REPLACE FUNCTION public.simulate_org_api_sync(p_organization text, p_content_type text, p_external_id text, p_title text, p_category text DEFAULT NULL::text, p_content_url text DEFAULT NULL::text, p_target_audience text DEFAULT 'both'::text, p_version text DEFAULT '1.0'::text, p_update_summary text DEFAULT NULL::text, p_image_url text DEFAULT NULL::text, p_condition_name text DEFAULT NULL::text, p_protocol_summary text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_content_id INTEGER;
    v_action TEXT;
    v_existing_id INTEGER;
    v_source_api TEXT;
    v_valid_orgs TEXT[] := ARRAY['who', 'ministry_of_health', 'doctors_syndicate', 'GAHI'];
BEGIN
    -- Validate organization
    IF p_organization != ALL(v_valid_orgs) THEN
        RETURN jsonb_build_object(
            'success', false,
            'error', 'Invalid organization: ' || p_organization
        );
    END IF;

    -- Validate content type
    IF p_content_type NOT IN ('article', 'guideline') THEN
        RETURN jsonb_build_object(
            'success', false,
            'error', 'Invalid content type: ' || p_content_type
        );
    END IF;

    -- Derive source_api name
    v_source_api := CASE p_organization
        WHEN 'who' THEN 'who_api'
        WHEN 'ministry_of_health' THEN 'moh_api'
        WHEN 'doctors_syndicate' THEN 'syndicate_api'
        WHEN 'GAHI' THEN 'gahi_api'
    END;

    -- ARTICLE SYNC
    IF p_content_type = 'article' THEN
        SELECT article_id INTO v_existing_id
        FROM health_articles
        WHERE external_id = p_external_id
          AND organization::TEXT = p_organization;

        IF v_existing_id IS NOT NULL THEN
            UPDATE health_articles
            SET title = p_title,
                category = p_category,
                content_url = p_content_url,
                target_audience = p_target_audience,
                image_url = p_image_url,
                last_synced_at = NOW()
            WHERE article_id = v_existing_id
            RETURNING article_id INTO v_content_id;

            v_action := 'updated';
        ELSE
            INSERT INTO health_articles (
                organization, title, category, content_url,
                target_audience, external_id, source_api, is_verified,
                image_url
            )
            VALUES (
                p_organization::organization_name, p_title, p_category, p_content_url,
                p_target_audience, p_external_id, v_source_api, true,
                p_image_url
            )
            RETURNING article_id INTO v_content_id;

            v_action := 'created';
        END IF;
        
    -- GUIDELINE SYNC
    ELSIF p_content_type = 'guideline' THEN
        SELECT id INTO v_existing_id
        FROM clinical_guidelines
        WHERE external_id = p_external_id
          AND organization = p_organization;

        IF v_existing_id IS NOT NULL THEN
            UPDATE clinical_guidelines
            SET title = p_title,
                category = p_category,
                content_url = p_content_url,
                version = p_version,
                update_summary = p_update_summary,
                target_audience = p_target_audience,
                condition_name = p_condition_name,
                protocol_summary = p_protocol_summary,
                last_synced_at = NOW(),
                updated_at = NOW()
            WHERE id = v_existing_id
            RETURNING id INTO v_content_id;

            v_action := 'updated';
        ELSE
            INSERT INTO clinical_guidelines (
                organization, title, category, content_url,
                version, external_id, source_api, update_summary,
                target_audience, condition_name, protocol_summary
            )
            VALUES (
                p_organization, p_title, p_category, p_content_url,
                p_version, p_external_id, v_source_api, p_update_summary,
                p_target_audience, p_condition_name, p_protocol_summary
            )
            RETURNING id INTO v_content_id;

            v_action := 'created';
        END IF;
    END IF;

    -- Log the sync
    INSERT INTO content_sync_log (
        source_organization, content_type, action,
        content_id, external_reference_id
    )
    VALUES (
        p_organization, p_content_type, v_action,
        v_content_id, p_external_id
    );

    RETURN jsonb_build_object(
        'success', true,
        'action', v_action,
        'content_id', v_content_id,
        'organization', p_organization,
        'content_type', p_content_type
    );
END;
$function$;