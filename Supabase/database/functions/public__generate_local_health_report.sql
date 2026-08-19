-- =============================================================================
-- Function: public.generate_local_health_report
-- =============================================================================

CREATE OR REPLACE FUNCTION public.generate_local_health_report(target_hospital_id text, report_start_date date, report_end_date date)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    _hospital_name text;
    _total_local_patients integer;
    _male_percentage numeric;
    _female_percentage numeric;
    _diabetes_percentage numeric;
    _hypertension_percentage numeric;
    _avg_heart_rate numeric;
    _avg_blood_oxygen numeric;
    _local_critical_alerts integer;
    _report_json jsonb;
BEGIN
    -- 1. التأكد من اسم المستشفى
    SELECT name INTO _hospital_name 
    FROM public.hospitals 
    WHERE hospital_id = target_hospital_id;

    IF _hospital_name IS NULL THEN
        RETURN jsonb_build_object('status', 'error', 'message', 'Hospital not found');
    END IF;

    -- 2. إجمالي المرضى في المستشفى دي بس
    SELECT count(*) INTO _total_local_patients 
    FROM public.patients 
    WHERE assigned_hospital_id = target_hospital_id;
    
    IF _total_local_patients = 0 THEN
        RETURN jsonb_build_object('hospital_name', _hospital_name, 'message', 'No patients assigned.');
    END IF;

    -- 3. النسب الديموغرافية (للمستشفى دي)
    SELECT 
        ROUND((count(*) FILTER (WHERE gender = 'male')::numeric / _total_local_patients) * 100, 2),
        ROUND((count(*) FILTER (WHERE gender = 'female')::numeric / _total_local_patients) * 100, 2)
    INTO _male_percentage, _female_percentage
    FROM public.patients
    WHERE assigned_hospital_id = target_hospital_id;

    -- 4. نسب الأمراض (للمستشفى دي)
    SELECT 
        ROUND((count(*) FILTER (WHERE has_diabetes)::numeric / _total_local_patients) * 100, 2),
        ROUND((count(*) FILTER (WHERE has_hypertension)::numeric / _total_local_patients) * 100, 2)
    INTO _diabetes_percentage, _hypertension_percentage
    FROM public.patients
    WHERE assigned_hospital_id = target_hospital_id;

    -- 5. متوسط العلامات الحيوية (للمرضى التابعين للمستشفى دي فقط)
    SELECT 
        ROUND(AVG(r.heart_rate)::numeric, 1),
        ROUND(AVG(r.blood_oxygen)::numeric, 1)
    INTO _avg_heart_rate, _avg_blood_oxygen
    FROM public.heart_health_readings r
    JOIN public.patients p ON r.patient_id = p.id
    WHERE p.assigned_hospital_id = target_hospital_id
    AND r.created_at BETWEEN report_start_date AND report_end_date;

    -- 6. رصد الحالات الحرجة (للمستشفى دي فقط)
    SELECT count(*)
    INTO _local_critical_alerts
    FROM public.emergency_alerts a
    JOIN public.patients p ON a.patient_id = p.id
    WHERE p.assigned_hospital_id = target_hospital_id
    AND a.created_at BETWEEN report_start_date AND report_end_date
    AND a.severity = 'critical';

    -- 7. بناء التقرير
    _report_json := jsonb_build_object(
        'meta', jsonb_build_object(
            'hospital', _hospital_name,
            'period_start', report_start_date,
            'period_end', report_end_date
        ),
        'stats', jsonb_build_object(
            'patient_count', _total_local_patients,
            'male_pct', _male_percentage,
            'female_pct', _female_percentage,
            'chronic_diseases', jsonb_build_object(
                 'diabetes', _diabetes_percentage,
                 'hypertension', _hypertension_percentage
            ),
            'avg_vitals', jsonb_build_object(
                'hr', COALESCE(_avg_heart_rate, 0),
                'spo2', COALESCE(_avg_blood_oxygen, 0)
            ),
            'critical_alerts', _local_critical_alerts
        )
    );

    RETURN _report_json;
END;
$function$;