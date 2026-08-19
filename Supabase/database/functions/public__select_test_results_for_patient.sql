-- =============================================================================
-- Function: public.select_test_results_for_patient
-- =============================================================================

CREATE OR REPLACE FUNCTION public.select_test_results_for_patient(in_patient_id uuid, in_hospital_id text, in_from_date timestamp with time zone, in_to_date timestamp with time zone)
 RETURNS TABLE(document_id integer, doc_type text, file_url text, description text, hospital_id text, created_at timestamp with time zone)
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
begin
  return query
    select
      md.document_id,
      md.doc_type::text,
      md.file_url,
      md.description,
      md.hospital_id,
      md.created_at
    from public.medical_documents md
    where md.patient_id = in_patient_id
      and md.hospital_id = in_hospital_id
      and md.doc_type = 'test_result'::text            -- نوع المستند تحليل
      and (in_from_date is null or md.created_at >= in_from_date)
      and (in_to_date   is null or md.created_at <= in_to_date)
    order by md.created_at desc;
end;
$function$;