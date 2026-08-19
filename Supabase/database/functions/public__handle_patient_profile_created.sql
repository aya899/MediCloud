-- =============================================================================
-- Function: public.handle_patient_profile_created
-- =============================================================================

CREATE OR REPLACE FUNCTION public.handle_patient_profile_created()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
BEGIN
    IF NEW.role::text = 'Patient' THEN
        INSERT INTO public.patients(id, first_name, last_name, national_id)
        VALUES(NEW.id, '', '', 'TEMP_' || NEW.id::text)
        ON CONFLICT (id) DO NOTHING;  -- prevent duplicate if trigger fires twice
    END IF;
    RETURN NEW;
END;
$function$;