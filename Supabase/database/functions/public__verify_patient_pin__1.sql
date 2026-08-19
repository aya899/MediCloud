-- =============================================================================
-- Function: public.verify_patient_pin
-- =============================================================================

CREATE OR REPLACE FUNCTION public.verify_patient_pin(p_id uuid, d_id uuid, entered_pin text)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    is_valid BOOLEAN;
    is_assigned_doctor BOOLEAN;
BEGIN
    --  Make sure that the doctor attempting to access the data is indeed the doctor assigned to the patient
    SELECT EXISTS (
        SELECT 1 FROM public.patients 
        WHERE id = p_id AND assigned_doctor_id = d_id
    ) INTO is_assigned_doctor;

    IF NOT is_assigned_doctor THEN
        RETURN FALSE; -- refuse if not the assigned doctor
    END IF;

    --Verify the PIN is correct
    SELECT EXISTS (
        SELECT 1 FROM public.patients 
        WHERE id = p_id AND secure_pin = entered_pin 
        AND (pin_expires_at IS NULL OR pin_expires_at > NOW())
    ) INTO is_valid;

    IF is_valid THEN
        -- Create an access record for this doctor and patient
        INSERT INTO public.doctor_patient_access (doctor_id, patient_id)
        VALUES (d_id, p_id);
        
        -- PIN (OTP Logic)
        UPDATE public.patients SET secure_pin = NULL WHERE id = p_id;
    END IF;

    RETURN is_valid;
END;
$function$;