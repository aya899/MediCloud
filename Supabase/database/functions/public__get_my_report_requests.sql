-- =============================================================================
-- Function: public.get_my_report_requests
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_my_report_requests()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_patient_id UUID;
    v_result JSON;
BEGIN
    v_patient_id := auth.uid();

    SELECT COALESCE(json_agg(json_build_object(
        'request_id', mrr.request_id,
        'hospital_id', mrr.hospital_id,
        'hospital_name', COALESCE(h.name, 'Unknown'),
        'status', mrr.status,
        'requester_type', mrr.requester_type,
        'requested_by_name', CASE
            WHEN mrr.requester_type = 'patient' THEN 'You'
            WHEN mrr.requester_type = 'doctor' THEN
                'Dr. ' || COALESCE(
                    (SELECT d.first_name || ' ' || d.last_name 
                     FROM doctors d WHERE d.doctor_id = mrr.doctor_id),
                    'Unknown'
                )
            ELSE 'Unknown'
        END,
        'rejection_reason', mrr.rejection_reason,
        'created_at', mrr.request_date,
        -- If sent, include report
        'report', CASE
            WHEN mrr.status = 'sent' THEN json_build_object(
                'pdf_url', mrr.report_pdf_url,
                'content_preview', LEFT(mrr.report_content, 200)
            )
            ELSE NULL
        END
    ) ORDER BY mrr.request_date DESC), '[]'::json)
    INTO v_result
    FROM medical_report_requests mrr
    LEFT JOIN hospitals h ON mrr.hospital_id = h.hospital_id
    WHERE mrr.patient_id = v_patient_id;

    RETURN json_build_object(
        'success', true,
        'requests', v_result,
        'total', (
            SELECT count(*)::int FROM medical_report_requests
            WHERE patient_id = v_patient_id
        ),
        'summary', (
            SELECT json_build_object(
                'pending', count(*) FILTER (WHERE status = 'pending')::int,
                'processing', count(*) FILTER (WHERE status = 'processing')::int,
                'sent', count(*) FILTER (WHERE status = 'sent')::int,
                'rejected', count(*) FILTER (WHERE status = 'rejected')::int
            )
            FROM medical_report_requests
            WHERE patient_id = v_patient_id
        )
    );
END;
$function$;