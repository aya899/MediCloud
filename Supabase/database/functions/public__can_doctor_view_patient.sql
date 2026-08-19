-- =============================================================================
-- Function: public.can_doctor_view_patient
-- =============================================================================

CREATE OR REPLACE FUNCTION public.can_doctor_view_patient(in_doctor_id uuid, in_patient_id uuid)
 RETURNS boolean
 LANGUAGE sql
AS $function$
  select exists (
    select 1
    from public.patients p
    join public.doctors d
      on d.doctor_id = p.assigned_doctor_id
    where p.id = in_patient_id
      and p.assigned_doctor_id = in_doctor_id
      and d.status = 'approved'  -- التشيك إن حالة الدكتور معتمدة / موثّقة
  );
$function$;