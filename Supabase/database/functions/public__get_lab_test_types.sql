-- =============================================================================
-- Function: public.get_lab_test_types
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_lab_test_types()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
BEGIN
  RETURN json_build_object(
    'success', true,
    'types', (
      SELECT json_agg(
        json_build_object(
          'id',          t.id,
          'name',        t.name,
          'unit',        t.unit,
          'category',    t.category,
          'description', t.description
        )
        ORDER BY t.category, t.name
      )
      FROM lab_test_types t
    )
  );
END;
$function$;