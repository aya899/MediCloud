-- =============================================================================
-- Function: public.get_my_medical_documents
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_my_medical_documents(p_doc_type text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_patient_id UUID;
    v_result JSON;
    v_total INT;
BEGIN
    v_patient_id := auth.uid();

    -- Validate doc_type
    IF p_doc_type NOT IN ('lab_result', 'full_medical_report') THEN
        RETURN json_build_object(
            'success', false,
            'error', 'Invalid doc_type. Use lab_result or full_medical_report'
        );
    END IF;

    -- LAB RESULTS → from lab_results + lab_test_types
    IF p_doc_type = 'lab_result' THEN

        SELECT count(*)::int INTO v_total
        FROM lab_results
        WHERE patient_id = v_patient_id;

        SELECT COALESCE(json_agg(json_build_object(
            'id', lr.id,
            'doc_type', 'lab_result',
            'test_name', ltt.name,
            'test_category', ltt.category,
            'test_description', ltt.description,
            'pdf_url', lr.pdf_url,
            'tested_at', lr.tested_at,
            'created_at', lr.created_at,
            'hospital', json_build_object(
                'hospital_id', h.hospital_id,
                'name', h.name
            ),
            'doctor', CASE
                WHEN lr.doctor_id IS NOT NULL THEN json_build_object(
                    'doctor_id', d.doctor_id,
                    'full_name', 'Dr. ' || d.first_name || ' ' || d.last_name
                )
                ELSE NULL
            END
        ) ORDER BY lr.tested_at DESC), '[]'::json)
        INTO v_result
        FROM lab_results lr
        LEFT JOIN lab_test_types ltt ON lr.test_type_id = ltt.id
        LEFT JOIN hospitals h ON lr.hospital_id = h.hospital_id
        LEFT JOIN doctors d ON lr.doctor_id = d.doctor_id
        WHERE lr.patient_id = v_patient_id;

    -- FULL MEDICAL REPORTS → from medical_report_requests (sent only)
    ELSIF p_doc_type = 'full_medical_report' THEN

        SELECT count(*)::int INTO v_total
        FROM medical_report_requests
        WHERE patient_id = v_patient_id
          AND status::text = 'sent'
          AND report_pdf_url IS NOT NULL;

        SELECT COALESCE(json_agg(json_build_object(
            'id', mrr.request_id,
            'doc_type', 'full_medical_report',
            'pdf_url', mrr.report_pdf_url,
            'report_content_preview', LEFT(mrr.report_content, 200),
            'request_date', mrr.request_date,
            'completion_date', mrr.completion_date,
            'requester_type', mrr.requester_type,
            'hospital', json_build_object(
                'hospital_id', h.hospital_id,
                'name', h.name
            ),
            'doctor', CASE
                WHEN mrr.doctor_id IS NOT NULL THEN json_build_object(
                    'doctor_id', d.doctor_id,
                    'full_name', 'Dr. ' || d.first_name || ' ' || d.last_name
                )
                ELSE NULL
            END
        ) ORDER BY mrr.completion_date DESC), '[]'::json)
        INTO v_result
        FROM medical_report_requests mrr
        LEFT JOIN hospitals h ON mrr.hospital_id = h.hospital_id
        LEFT JOIN doctors d ON mrr.doctor_id = d.doctor_id
        WHERE mrr.patient_id = v_patient_id
          AND mrr.status::text = 'sent'
          AND mrr.report_pdf_url IS NOT NULL;

    END IF;

    RETURN json_build_object(
        'success', true,
        'doc_type', p_doc_type,
        'documents', v_result,
        'total', v_total
    );
END;
$function$;