-- =============================================================================
-- Function: public.update_patient_profile
-- =============================================================================

CREATE OR REPLACE FUNCTION public.update_patient_profile(in_patient_id uuid, in_first_name text, in_last_name text, in_phone_number text, in_birth_date date, in_gender text, in_blood_type text, in_has_diabetes boolean, in_has_hypertension boolean, in_is_smoker boolean)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
begin
  -- نحدّث صف المريض بناءً على الـ ID
  -- coalesce(...) معناها: لو القيمة الجديدة NULL سيب القديمة زي ما هي
  update public.patients
  set
    first_name       = coalesce(in_first_name, first_name),                         -- تحديث الاسم الأول
    last_name        = coalesce(in_last_name, last_name),                           -- تحديث اسم العائلة
    phone_number     = coalesce(in_phone_number, phone_number),                     -- تحديث رقم الموبايل
    birth_date       = coalesce(in_birth_date, birth_date),                         -- تحديث تاريخ الميلاد
    gender           = coalesce(in_gender::public.gender, gender),                  -- تحديث النوع (ENUM)
    blood_type       = coalesce(in_blood_type::public.blood_type, blood_type),      -- تحديث فصيلة الدم (ENUM)
    has_diabetes     = coalesce(in_has_diabetes, has_diabetes),                     -- تحديث حالة السكري
    has_hypertension = coalesce(in_has_hypertension, has_hypertension),             -- تحديث حالة الضغط
    is_smoker        = coalesce(in_is_smoker, is_smoker)                            -- تحديث حالة التدخين
  where id = in_patient_id;                                                         -- شرط: نفس المريض
end;
$function$;