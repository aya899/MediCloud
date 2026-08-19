-- =============================================================================
-- Function: public.get_hospital_report_requests
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_hospital_report_requests(p_status text DEFAULT NULL::text, p_limit integer DEFAULT 10, p_offset integer DEFAULT 0)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_hospital_id TEXT;
  v_requests    JSON;
  v_total       INTEGER;
BEGIN
  SELECT hospital_id INTO v_hospital_id
  FROM hospitals WHERE auth_id = auth.uid();

  IF v_hospital_id IS NULL THEN
    RETURN json_build_object('success', false, 'error', 'Hospital not found');
  END IF;

  IF p_status IS NOT NULL
     AND p_status NOT IN ('pending', 'processing', 'sent', 'rejected', 'cancelled') THEN
    RETURN json_build_object('success', false, 'error', 'Invalid status');
  END IF;

  SELECT COUNT(*) INTO v_total
  FROM medical_report_requests
  WHERE hospital_id = v_hospital_id
    AND (p_status IS NULL OR status::TEXT = p_status);

  SELECT json_agg(
    json_build_object(
      'requestId',       r.request_id,
      'requesterType',   r.requester_type,
      'status',          r.status,
      'requestedAt',     r.request_date,
      'respondedAt',     r.completion_date,
      'rejectionReason', r.rejection_reason,
      'hasReport',       r.report_pdf_url IS NOT NULL,
      'report_pdf_url', r.report_pdf_url,

      'availableActions', CASE
        WHEN r.status::TEXT = 'pending'
          THEN '["processing", "reject", "generate_report"]'::JSON
        WHEN r.status::TEXT = 'processing'
          THEN '["generate_report", "reject"]'::JSON
        WHEN r.status::TEXT = 'sent'
          THEN '[]'::JSON
        WHEN r.status::TEXT = 'cancelled'
          THEN '[]'::JSON
        ELSE '[]'::JSON
      END,

      'doctor', CASE
        WHEN r.requester_type = 'doctor' THEN json_build_object(
          'doctorId',  d.doctor_id,
          'firstName', d.first_name,
          'lastName',  d.last_name,
          'phone',     d.phone_number
        )
        ELSE NULL
      END,

      'patient', json_build_object(
        'patientId', p.id,
        'firstName', p.first_name,
        'lastName',  p.last_name,
        'phone',     p.phone_number,
        'bloodType', p.blood_type,
        'age',       DATE_PART('year', AGE(p.birth_date))::INT
      ),

      -- Only lab results count now
      'availableData', json_build_object(
        'labResultsCount', (
          SELECT COUNT(*) FROM lab_results
          WHERE patient_id = r.patient_id
            AND hospital_id = v_hospital_id
        ),
        'carePlansCount', (
          SELECT COUNT(*) FROM care_plans
          WHERE patient_id = r.patient_id
        )
      )
    )
    ORDER BY r.request_date DESC
  )
  INTO v_requests
  FROM medical_report_requests r
  LEFT JOIN doctors  d ON d.doctor_id = r.doctor_id
  LEFT JOIN patients p ON p.id        = r.patient_id
  WHERE r.hospital_id = v_hospital_id
    AND (p_status IS NULL OR r.status::TEXT = p_status)
  LIMIT p_limit OFFSET p_offset;

  RETURN json_build_object(
    'success',  true,
    'total',    v_total,
    'limit',    p_limit,
    'offset',   p_offset,
    'requests', COALESCE(v_requests, '[]'::JSON)
  );
END;
$function$;