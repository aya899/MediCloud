-- =============================================================================
-- Function: public.get_final_health_report
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_final_health_report()
 RETURNS json
 LANGUAGE plpgsql
AS $function$
DECLARE
    result json;
BEGIN
    SELECT json_build_object(
        'report_header', 'Patient Health Status Insights',
        'report_data', (
            SELECT json_agg(
                json_build_object(
                    'claim_id', ic.claim_id,
                    'patient_id', ic.patient_id,
                    'patient_name', ic."Patient_name", 
                    'procedure_name', ic.procedure_name,
                    'created_at', ic.created_at,
                    'medical_analysis', (
                        SELECT json_build_object(
                            'diagnosis', md.diagnosis_name,
                            'severity', ds.overall_severity
                        )
                        FROM public.diagnostic_sessions ds
                        JOIN public.medical_diagnoses md ON ds.final_diagnosis_id = md.diagnosis_id
                        WHERE ds.patient_id = ic.patient_id
                        LIMIT 1
                    )
                )
            )
            FROM public.insurance_claims ic
        )
    ) INTO result;

    RETURN result;
END;
$function$;