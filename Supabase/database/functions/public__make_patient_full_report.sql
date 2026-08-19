-- =============================================================================
-- Function: public.make_patient_full_report
-- =============================================================================

CREATE OR REPLACE FUNCTION public.make_patient_full_report(in_patient_id uuid, in_hospital_id text)
 RETURNS TABLE(request_id integer, request_status text, request_date timestamp with time zone, completion_date timestamp with time zone, document_id integer, doc_type text, file_url text, description text, hospital_id text, document_date timestamp with time zone)
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
declare
  v_request_id integer;
begin
  -- 1) لو فيه طلب سابق pending لنفس المريض والمستشفى، استخدمه
  select request_id
  into v_request_id
  from public.medical_report_requests
  where patient_id = in_patient_id
    and hospital_id = in_hospital_id
    and status = 'pending'
  order by request_date desc
  limit 1;

  -- 2) لو مفيش، اعمل طلب جديد (يمثل P17/P29 عند المستشفى)
  if v_request_id is null then
    insert into public.medical_report_requests (patient_id, hospital_id, status)
    values (in_patient_id, in_hospital_id, 'pending')
    returning request_id into v_request_id;
  end if;

  -- 3) رجّع بيانات الطلب + كل مستندات الملف الطبي الكامل
  return query
    select
      r.request_id,
      (r.status)::text as request_status,
      r.request_date,
      r.completion_date,
      md.document_id,
      (md.doc_type)::text,
      md.file_url,
      md.description,
      md.hospital_id,
      md.created_at as document_date
    from public.medical_report_requests r
    left join public.medical_documents md
      on md.patient_id = r.patient_id
     and md.hospital_id = r.hospital_id
    where r.request_id = v_request_id
    order by md.created_at asc;

end;
$function$;