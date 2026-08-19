-- =============================================================================
-- Function: public.register_new_user
-- =============================================================================

CREATE OR REPLACE FUNCTION public.register_new_user()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_role TEXT;
BEGIN
    -- Normalize: 'doctor' → 'Doctor', 'manager' → 'Manager', etc.
    v_role := INITCAP(LOWER(TRIM(NEW.raw_user_meta_data->>'role')));

    -- Whitelist now includes 'Manager'
    IF v_role NOT IN ('Patient', 'Doctor', 'Hospital', 'Manager') THEN
        RAISE EXCEPTION 'Invalid role: %', v_role;
    END IF;

    INSERT INTO profiles (id, email, role)
    VALUES (NEW.id, NEW.email, v_role::user_role);  -- 👈 cast added

    RETURN NEW;
END;
$function$;