-- =============================================================================
-- Function: public.generate_global_health_report
-- =============================================================================

CREATE OR REPLACE FUNCTION public.generate_global_health_report(report_start_date date, report_end_date date)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    -- تعريف المتغيرات
    _total_patients integer;
    _male_percentage numeric;
    _female_percentage numeric;
    _diabetes_percentage numeric;
    _hypertension_percentage numeric;
    _avg_heart_rate numeric;
    _avg_blood_oxygen numeric;
    _total_critical_alerts integer;
    _report_json jsonb;
BEGIN
    -- 1. حساب إجمالي عدد المرضى المسجلين في النظام
    SELECT count(*) INTO _total_patients FROM public.patients;
    
    -- حماية من الخطأ لو قاعدة البيانات فارغة تماماً
    IF _total_patients = 0 THEN
        RETURN jsonb_build_object(
            'status', 'empty', 
            'message', 'No patient records found in the system yet.'
        );
    END IF;

    -- 2. حساب النسب الديموغرافية (ذكور/إناث)
    SELECT 
        ROUND((count(*) FILTER (WHERE gender = 'male')::numeric / _total_patients) * 100, 2),
        ROUND((count(*) FILTER (WHERE gender = 'female')::numeric / _total_patients) * 100, 2)
    INTO _male_percentage, _female_percentage
    FROM public.patients;

    -- 3. حساب نسب انتشار الأمراض المزمنة
    SELECT 
        ROUND((count(*) FILTER (WHERE has_diabetes)::numeric / _total_patients) * 100, 2),
        ROUND((count(*) FILTER (WHERE has_hypertension)::numeric / _total_patients) * 100, 2)
    INTO _diabetes_percentage, _hypertension_percentage
    FROM public.patients;

    -- 4. حساب متوسط العلامات الحيوية (فقط للقراءات المسجلة في الفترة المحددة)
    SELECT 
        ROUND(AVG(heart_rate)::numeric, 1),
        ROUND(AVG(blood_oxygen)::numeric, 1)
    INTO _avg_heart_rate, _avg_blood_oxygen
    FROM public.heart_health_readings
    WHERE created_at BETWEEN report_start_date AND report_end_date;

    -- 5. رصد المخاطر (عدد الحالات الحرجة في الفترة المحددة)
    SELECT count(*)
    INTO _total_critical_alerts
    FROM public.emergency_alerts
    WHERE created_at BETWEEN report_start_date AND report_end_date
    AND severity = 'critical';

    -- 6. بناء وإرجاع التقرير النهائي بصيغة JSON
    _report_json := jsonb_build_object(
        'meta_data', jsonb_build_object(
            'report_generated_at', now(),
            'period_start', report_start_date,
            'period_end', report_end_date,
            'target_audience', ARRAY['Ministry of Health', 'WHO']
        ),
        'statistics', jsonb_build_object(
            'total_registered_patients', _total_patients,
            'demographics', jsonb_build_object(
                'male_percentage', _male_percentage,
                'female_percentage', _female_percentage
            ),
            'chronic_diseases', jsonb_build_object(
                'diabetes_rate', _diabetes_percentage,
                'hypertension_rate', _hypertension_percentage
            ),
            'vital_signs_average', jsonb_build_object(
                'heart_rate', COALESCE(_avg_heart_rate, 0), -- 0 if no readings found
                'blood_oxygen', COALESCE(_avg_blood_oxygen, 0)
            ),
            'risk_indicators', jsonb_build_object(
                'critical_alerts_count', _total_critical_alerts
            )
        )
    );

    RETURN _report_json;
END;
$function$;