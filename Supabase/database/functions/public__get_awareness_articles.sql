-- =============================================================================
-- Function: public.get_awareness_articles
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_awareness_articles(p_organization text DEFAULT NULL::text, p_limit integer DEFAULT 20, p_offset integer DEFAULT 0)
 RETURNS TABLE(article_id integer, organization text, title text, content_url text, target_audience text, published_at timestamp with time zone)
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE 
  v_is_patient BOOLEAN;
  v_is_doctor BOOLEAN;
BEGIN 
  SELECT EXISTS (SELECT 1 FROM patients WHERE id = auth.uid()) INTO v_is_patient;
  SELECT EXISTS (SELECT 1 FROM doctors WHERE doctor_id = auth.uid()) INTO v_is_doctor;
  RETURN QUERY 
  SELECT ha.article_id,ha.organization::TEXT,ha.title,ha.content_url,ha.target_audience,ha.published_at
  FROM health_articles ha 
  WHERE (p_organization IS NULL OR ha.organization::TEXT = p_organization)
  AND (
    (v_is_patient AND ha.target_audience IN ('patient','both')) OR 
    (v_is_doctor AND ha.target_audience IN ('doctor', 'both'))
  )
  ORDER BY ha.published_at DESC 
  LIMIT p_limit OFFSET p_offset;
END;
$function$;