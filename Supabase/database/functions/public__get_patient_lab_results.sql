-- =============================================================================
-- Function: public.get_patient_lab_results
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_patient_lab_results(p_patient_id uuid DEFAULT NULL::uuid, p_category text DEFAULT NULL::text, p_limit integer DEFAULT 20, p_offset integer DEFAULT 0)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_caller_id  UUID;
  v_patient_id UUID;
  v_results    JSON;
  v_total      INTEGER;
BEGIN
  v_caller_id := auth.uid();

  -- Resolve caller role
  IF EXISTS (SELECT 1 FROM patients WHERE id = v_caller_id) THEN
    v_patient_id := v_caller_id;
  ELSIF EXISTS (SELECT 1 FROM doctors WHERE doctor_id = v_caller_id) THEN
    IF p_patient_id IS NULL THEN
      RETURN json_build_object('success', false, 'error', 'patient_id is required for doctors');
    END IF;
    v_patient_id := p_patient_id;
  ELSE
    RETURN json_build_object('success', false, 'error', 'Unauthorized');
  END IF;

  SELECT COUNT(*) INTO v_total
  FROM lab_results r
  JOIN lab_test_types t ON t.id = r.test_type_id
  WHERE r.patient_id = v_patient_id
    AND (p_category IS NULL OR t.category = p_category);

  SELECT json_agg(
    json_build_object(
      'resultId',   r.id,
      'testName',   t.name,
      'category',   t.category,
      'unit',       t.unit,
      'pdfUrl',     r.pdf_url,
      'testedAt',   r.tested_at,
      'hospital',   json_build_object(
        'hospitalId', h.hospital_id,
        'name',       h.name
      )
    )
    ORDER BY r.tested_at DESC
  )
  INTO v_results
  FROM lab_results r
  JOIN lab_test_types  t ON t.id = r.test_type_id
  JOIN hospitals h ON h.hospital_id  = r.hospital_id
  WHERE r.patient_id = v_patient_id
    AND (p_category IS NULL OR t.category = p_category)
  LIMIT p_limit OFFSET p_offset;

  RETURN json_build_object(
    'success', true,
    'total',   v_total,
    'results', COALESCE(v_results, '[]'::JSON)
  );
END;
$function$;