-- =============================================================================
-- Function: public.update_doctor_syndicate_status
-- =============================================================================

CREATE OR REPLACE FUNCTION public.update_doctor_syndicate_status(input_syndicate_number text, input_new_status text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
declare
    affected_rows int;
    current_doctor_name text;
begin
    -- 1. محاولة تحديث الحالة مباشرة
    update public.doctors_syndicate
    set 
        status = input_new_status,
        updated_at = now() -- مهم جداً نحدث وقت التعديل عشان نعرف آخر مرة الحالة اتغيرت امتى
    where syndicate_number = input_syndicate_number
    returning full_name into current_doctor_name; -- بنرجع الاسم عشان نستخدمه في رسالة التأكيد

    -- 2. التأكد هل التحديث حصل فعلاً ولا الدكتور مش موجود؟
    get diagnostics affected_rows = row_count;

    if affected_rows = 0 then
        -- لو مفيش ولا صف اتأثر، يبقى رقم الكارنيه غلط
        return json_build_object(
            'success', false,
            'error', 'Doctor with this Syndicate Number not found.'
        );
    else
        -- 3. الرد الناجح للنقابة
        return json_build_object(
            'success', true,
            'doctor_name', current_doctor_name,
            'new_status', input_new_status,
            'message', 'Status updated successfully. System synchronized.'
        );
    end if;

exception when others then
    return json_build_object('success', false, 'error', SQLERRM);
end;
$function$;