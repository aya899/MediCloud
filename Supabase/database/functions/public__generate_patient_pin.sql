-- =============================================================================
-- Function: public.generate_patient_pin
-- =============================================================================

CREATE OR REPLACE FUNCTION public.generate_patient_pin()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    v_pin TEXT;
BEGIN
    -- Generate random 6-digit PIN
    v_pin := LPAD(floor(random() * 1000000)::int::text, 6, '0');

    UPDATE patients SET
        pin_code = v_pin,
        pin_expires_at = now() + interval '30 days'
    WHERE id = auth.uid();

    IF NOT FOUND THEN
        RETURN json_build_object('success', false, 'error', 'Patient not found');
    END IF;

    RETURN json_build_object(
        'success', true, 
        'pin', v_pin,
        'expires_at', (now() + interval '30 days')
    );
END;
$function$;