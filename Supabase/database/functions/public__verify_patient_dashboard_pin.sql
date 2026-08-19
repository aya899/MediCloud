-- =============================================================================
-- Function: public.verify_patient_dashboard_pin
-- =============================================================================

CREATE OR REPLACE FUNCTION public.verify_patient_dashboard_pin(input_doctor_id uuid, input_patient_id uuid, input_pin text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
declare
    is_related boolean;
    stored_pin text;
begin
    -- 1. الخطوة الأولى: التحقق من العلاقة (Check Relation)
    -- هل المريض ده أصلاً كشف عند الدكتور ده أو عنده موعد؟
    -- افترضت إن عندك جدول اسمه appointments أو doctor_patient_link
    -- *ملاحظة: غير اسم الجدول (appointments) واسم الأعمدة حسب اللي عندك في الداتابيز*
    select exists(
        select 1 
        from public.appointments  -- <== غير ده لاسم جدول الحجوزات عندك
        where doctor_id = input_doctor_id 
        and patient_id = input_patient_id
        and status in ('active', 'completed', 'ongoing') -- نتأكد إن العلاقة سارية
    ) into is_related;

    -- لو مفيش علاقة بينهم، ارفض فوراً
    if is_related = false then
        return json_build_object(
            'success', false, 
            'error', 'Access Denied: You do not have an active relationship with this patient.'
        );
    end if;

    -- 2. الخطوة الثانية: جلب الـ PIN الخاص بالمريض
    select dashboard_pin into stored_pin -- <== غير dashboard_pin لاسم العمود اللي فيه الـ PIN
    from public.patient_information
    where id = input_patient_id;

    -- لو المريض مش حاطط PIN أصلاً
    if stored_pin is null then
         return json_build_object(
            'success', false, 
            'error', 'This patient has not set a dashboard PIN yet.'
        );
    end if;

    -- 3. الخطوة الثالثة: مقارنة الـ PIN
    if stored_pin = input_pin then
        return json_build_object(
            'success', true, 
            'message', 'PIN Verified. Access Granted.'
        );
    else
        return json_build_object(
            'success', false, 
            'error', 'Invalid PIN. Please ask the patient for the correct code.'
        );
    end if;

exception when others then
    return json_build_object('success', false, 'error', SQLERRM);
end;
$function$;