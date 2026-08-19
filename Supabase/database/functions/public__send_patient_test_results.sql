-- =============================================================================
-- Function: public.send_patient_test_results
-- =============================================================================

CREATE OR REPLACE FUNCTION public.send_patient_test_results(in_patient_id uuid, in_hospital_id text)
 RETURNS TABLE(document_id integer, doc_type text, file_url text, description text, hospital_id text, created_at timestamp with time zone)
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
begin
  -- نفترض إن المستشفى بالفعل خزّنت نتائج التحاليل في جدول medical_documents
  -- وبنفلتر هنا على: المريض + المستشفى + نوع المستند = نتيجة تحليل

  return query
    select
      md.document_id,
      md.doc_type::text,
      md.file_url,
      md.description,
      md.hospital_id,
      md.created_at
    from public.medical_documents md
    where md.patient_id = in_patient_id          -- نفس المريض
      and md.hospital_id = in_hospital_id        -- نفس المستشفى
      and md.doc_type = 'test_result'::text      -- نوع المستند نتيجة تحليل
    order by md.created_at desc;                 -- الأحدث أولاً لسهولة العرض على الشاشة
end;
$function$;