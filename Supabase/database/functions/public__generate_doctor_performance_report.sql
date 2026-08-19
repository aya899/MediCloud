-- =============================================================================
-- Function: public.generate_doctor_performance_report
-- =============================================================================

CREATE OR REPLACE FUNCTION public.generate_doctor_performance_report(target_doctor_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    -- متغيرات لتخزين البيانات المسترجعة
    _doc_name text;
    _syndicate_num text;
    _hospital_name text;
    _specialization text;
    _performance_score numeric;
    _years_exp integer;
    _syndicate_status text;
    _active_patients_count integer;
    _complaints_count integer;
    _calculated_status text;
    _report_json jsonb;
BEGIN
    -- 1. جلب البيانات الأساسية للدكتور والمستشفى والنقابة (JOIN)
    SELECT 
        d.first_name || ' ' || d.last_name,
        d.syndicate_number,
        h.name,
        s.specialization,
        s.performance_score,
        s.years_of_experience,
        s.status::text -- تحويل الـ Enum لنص لتجنب المشاكل
    INTO 
        _doc_name, _syndicate_num, _hospital_name, 
        _specialization, _performance_score, _years_exp, _syndicate_status
    FROM public.doctors d
    LEFT JOIN public.hospitals h ON d.hospital_id = h.hospital_id
    LEFT JOIN public.syndicate_doctors_list s ON d.syndicate_number = s.syndicate_number
    WHERE d.doctor_id = target_doctor_id;

    -- لو الدكتور مش موجود، نرجع رسالة خطأ
    IF _doc_name IS NULL THEN
        RETURN jsonb_build_object('status', 'error', 'message', 'Doctor not found');
    END IF;

    -- 2. حساب حجم العمل (عدد المرضى المسندين للدكتور حالياً)
    SELECT count(*) 
    INTO _active_patients_count
    FROM public.patients
    WHERE assigned_doctor_id = target_doctor_id;

    -- 3. حساب عدد الشكاوى المقدمة ضد الدكتور
    SELECT count(*) 
    INTO _complaints_count
    FROM public.doctor_complaints
    WHERE com_doctor_id = target_doctor_id;

    -- 4. تحديد "حالة التقرير" بناءً على الأرقام (Logic للنقابة)
    -- لو التقييم أقل من 3 أو فيه أكثر من 3 شكاوى، نعتبره "تحت المراجعة"
    IF _performance_score < 3.0 OR _complaints_count > 3 THEN
        _calculated_status := 'UNDER_REVIEW';
    ELSE
        _calculated_status := 'GOOD_STANDING';
    END IF;

    -- 5. بناء ملف JSON النهائي
    _report_json := jsonb_build_object(
        'report_metadata', jsonb_build_object(
            'generated_at', now(),
            'destination', 'Doctors Syndicate',
            'report_type', 'PERFORMANCE_EVALUATION'
        ),
        'doctor_identity', jsonb_build_object(
            'full_name', _doc_name,
            'syndicate_number', _syndicate_num,
            'current_hospital', _hospital_name
        ),
        'professional_metrics', jsonb_build_object(
            'specialization', _specialization,
            'years_of_experience', _years_exp,
            'syndicate_status', _syndicate_status,
            'performance_score', _performance_score
        ),
        'activity_log', jsonb_build_object(
            'active_patients', _active_patients_count,
            'complaints_filed', _complaints_count
        ),
        'final_assessment', jsonb_build_object(
            'status', _calculated_status,
            'recommendation', CASE 
                WHEN _calculated_status = 'UNDER_REVIEW' THEN 'Investigate recent complaints.'
                ELSE 'Maintain current license.'
            END
        )
    );

    RETURN _report_json;
END;
$function$;