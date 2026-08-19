-- =============================================================================
-- Function: public.create_default_patient_insurance
-- =============================================================================

CREATE OR REPLACE FUNCTION public.create_default_patient_insurance()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
begin

insert into patient_insurance_coverage (
    patient_id,
    insurance_number,
    coverage_start_date,
    plan_type,
    is_active,
    is_verified,
    provider_id,
    created_at
)
values (
    new.id,
    'GAHI-' || substring(new.id::text,1,8),
    current_date,
    'standard',
    true,
    true,
    23,
    now()
);

return new;

end;
$function$;