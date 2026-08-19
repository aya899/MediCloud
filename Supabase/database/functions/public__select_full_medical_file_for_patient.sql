-- =============================================================================
-- Function: public.select_full_medical_file_for_patient
-- =============================================================================

CREATE OR REPLACE FUNCTION public.select_full_medical_file_for_patient(in_patient_id uuid, in_hospital_id text)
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
    order by md.created_at asc;
end;
$function$;