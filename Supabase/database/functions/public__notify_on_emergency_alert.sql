-- =============================================================================
-- Function: public.notify_on_emergency_alert
-- =============================================================================

CREATE OR REPLACE FUNCTION public.notify_on_emergency_alert()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE 
    v_doctor_id UUID;
    v_patient_name TEXT ;
BEGIN 
    SELECT assigned_doctor_id, first_name ||' '||last_name
    INTO v_doctor_id,v_patient_name
    FROM patients WHERE id =NEW.patient_id;

    INSERT INTO patient_notifications(patient_id,notification_type,message)
    VALUES (NEW.patient_id,'emergency',NEW.message);

    IF v_doctor_id IS NOT NULL THEN 
    INSERT INTO doctor_notifications(doctor_id,notification_type,title,message)
    VALUES(v_doctor_id,'emergency_alert','Emergency: '||v_patient_name,NEW.message);
    END IF ;
    RETURN NEW;
END;
$function$;