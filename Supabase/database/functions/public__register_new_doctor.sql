-- =============================================================================
-- Function: public.register_new_doctor
-- =============================================================================

CREATE OR REPLACE FUNCTION public.register_new_doctor(p_first_name text, p_last_name text, p_syndicate_number text, p_hospital_id text, p_phone text, p_gender text, p_birth_date date)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    v_user_id uuid;
    v_syndicate_exists boolean;
BEGIN
    -- 1. التأكد من هوية المستخدم
    v_user_id := auth.uid();
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'يجب تسجيل الدخول أولاً';
    END IF;

    -- 2. التحقق من رقم النقابة
    SELECT EXISTS (
        SELECT 1 FROM public.syndicate_doctors_list 
        WHERE syndicate_number = p_syndicate_number
    ) INTO v_syndicate_exists;

    IF NOT v_syndicate_exists THEN
        RAISE EXCEPTION 'رقم النقابة غير صحيح وغير مسجل لدينا';
    END IF;

    -- 3. تسجيل البيانات (مع تصحيح نوع الجندر)
    INSERT INTO public.doctors (
        doctor_id, first_name, last_name, syndicate_number,
        hospital_id, phone_number, gender, birth_date, status
    )
    VALUES (
        v_user_id, p_first_name, p_last_name, p_syndicate_number,
        p_hospital_id, p_phone, 
        p_gender::gender_type, -- التعديل هنا: حولنا النص للنوع الصحيح
        p_birth_date, 'pending'
    );

    RETURN json_build_object('status', 'success', 'message', 'Doctor registered successfully');

EXCEPTION
    WHEN unique_violation THEN
        RAISE EXCEPTION 'هذا الطبيب مسجل بالفعل';
    WHEN OTHERS THEN
        RAISE EXCEPTION 'حدث خطأ: %', SQLERRM;
END;
$function$;