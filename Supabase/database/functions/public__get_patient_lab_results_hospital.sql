-- =============================================================================
-- Function: public.get_patient_lab_results_hospital
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_patient_lab_results_hospital(p_patient_id uuid, p_category text DEFAULT NULL::text, p_limit integer DEFAULT 20, p_offset integer DEFAULT 0)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_hospital_id TEXT;
  v_results     JSON;
  v_total       INTEGER;
BEGIN
  SELECT hospital_id INTO v_hospital_id
  FROM hospitals WHERE auth_id = auth.uid();

  IF v_hospital_id IS NULL THEN
    RETURN json_build_object('success', false, 'error', 'Hospital not found');
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM patients
    WHERE id                 = p_patient_id
      AND assigned_hospital_id = v_hospital_id
  ) THEN
    RETURN json_build_object('success', false, 'error', 'Patient not found or not assigned to this hospital');
  END IF;

  SELECT COUNT(*) INTO v_total
  FROM lab_results r
  JOIN lab_test_types t ON t.id = r.test_type_id
  WHERE r.patient_id  = p_patient_id
    AND r.hospital_id = v_hospital_id
    AND (p_category IS NULL OR t.category = p_category);

  SELECT json_agg(
    json_build_object(
      'resultId',  r.id,
      'testName',  t.name,
      'category',  t.category,
      'unit',      t.unit,
      'pdfUrl',    r.pdf_url,
      'testedAt',  r.tested_at,

      -- hospital info
      'uploadedBy', json_build_object(
        'hospitalId', h.hospital_id,
        'name',       h.name
      ),

      -- assigned doctor of this patient
      'doctor', CASE
        WHEN d.doctor_id IS NOT NULL THEN json_build_object(
          'doctorId',  d.doctor_id,
          'firstName', d.first_name,
          'lastName',  d.last_name
        )
        ELSE NULL
      END
    )
    ORDER BY r.tested_at DESC
  )
  INTO v_results
  FROM lab_results    r
  JOIN lab_test_types t ON t.id          = r.test_type_id
  JOIN hospitals      h ON h.hospital_id = r.hospital_id
  -- join patient to get assigned doctor
  JOIN patients       p ON p.id          = r.patient_id
  LEFT JOIN doctors   d ON d.doctor_id   = p.assigned_doctor_id
  WHERE r.patient_id  = p_patient_id
    AND r.hospital_id = v_hospital_id
    AND (p_category IS NULL OR t.category = p_category)
  LIMIT p_limit OFFSET p_offset;

  RETURN json_build_object(
    'success', true,
    'total',   v_total,
    'limit',   p_limit,
    'offset',  p_offset,
    'results', COALESCE(v_results, '[]'::JSON)
  );
END;
$function$;