-- =============================================================================
-- Function: public.get_doctor_medical_report_requests
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_doctor_medical_report_requests(p_status text DEFAULT NULL::text, p_limit integer DEFAULT 10, p_offset integer DEFAULT 0)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
  v_doctor_id UUID;
  v_requests  JSON;
  v_total     INTEGER;
BEGIN
  v_doctor_id := auth.uid();
 
  -- Make sure caller is a doctor
  IF NOT EXISTS (SELECT 1 FROM doctors WHERE doctor_id = v_doctor_id) THEN
    RETURN json_build_object('error', 'Only doctors can view their requests');
  END IF;
 
  -- Validate status filter if provided
  IF p_status IS NOT NULL AND p_status NOT IN ('pending', 'processing', 'sent', 'rejected','cancelled') THEN
    RETURN json_build_object('error', 'Invalid status. Must be pending, processing, sent, rejected, or cancelled');
  END IF;
 
  -- Get total count for pagination
  SELECT COUNT(*) INTO v_total
  FROM medical_report_requests
  WHERE doctor_id = v_doctor_id
    AND (p_status IS NULL OR status::TEXT = p_status);
 
  -- Get requests with hospital and patient info joined
  SELECT json_agg(
    json_build_object(
      'requestId',        r.request_id,
      'status',           r.status,
      'requestedAt',      r.request_date,
      'respondedAt',      r.completion_date,
      'rejectionReason',  r.rejection_reason,
      'hasReport',        r.report_pdf_url IS NOT NULL,
      'reportUrl',        r.report_pdf_url,
      'reportPreview',    LEFT(r.report_content, 200),
      'hospital', json_build_object(
        'hospitalId',  h.hospital_id,
        'name',        h.name,
        'city',        h.city,
        'phone',       h.phone
      ),
      'patient', json_build_object(
        'firstName',   p.first_name,
        'lastName',    p.last_name
      )
    )
    ORDER BY r.request_date DESC
  )
  INTO v_requests
  FROM medical_report_requests r
  LEFT JOIN hospitals h ON h.hospital_id = r.hospital_id
  LEFT JOIN patients  p ON p.id = r.patient_id
  WHERE r.doctor_id = v_doctor_id
    AND (p_status IS NULL OR r.status::TEXT = p_status)
  LIMIT  p_limit
  OFFSET p_offset;
 
  RETURN json_build_object(
    'success',  true,
    'total',    v_total,
    'limit',    p_limit,
    'offset',   p_offset, --start from what
    'requests', COALESCE(v_requests, '[]'::JSON)
  );
END;
$function$;