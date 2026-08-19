-- =============================================================================
-- Function: public.acknowledge_care_plan
-- =============================================================================

CREATE OR REPLACE FUNCTION public.acknowledge_care_plan(p_plan_id uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_patient_id UUID;
    v_doctor_id UUID;
BEGIN
    v_patient_id := auth.uid();

    -- Verify plan belongs to patient and not already acknowledged
    SELECT doctor_id INTO v_doctor_id
    FROM care_plans
    WHERE id = p_plan_id
      AND patient_id = v_patient_id
      AND is_acknowledged = false;

    IF v_doctor_id IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Care plan not found or already acknowledged');
    END IF;

    UPDATE care_plans
    SET is_acknowledged = true,
        acknowledged_at = NOW()
    WHERE id = p_plan_id;

    -- Notify doctor that patient read the plan
    INSERT INTO doctor_notifications (doctor_id, notification_type, title, message)
    VALUES (
        v_doctor_id,
        'care_plan_acknowledged',
        'Care Plan Acknowledged',
        'Your patient has reviewed and acknowledged the care plan.'
    );

    RETURN json_build_object(
        'success', true,
        'message', 'Care plan acknowledged'
    );
END;
$function$;