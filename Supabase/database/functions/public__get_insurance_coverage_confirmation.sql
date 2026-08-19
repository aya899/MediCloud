-- =============================================================================
-- Function: public.get_insurance_coverage_confirmation
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_insurance_coverage_confirmation(p_patient_id uuid)
 RETURNS json
 LANGUAGE plpgsql
AS $function$
DECLARE v_result JSON;
BEGIN
  SELECT json_build_object(
    'summary', json_build_object(
      'patient_name',        pat.first_name || ' ' || pat.last_name,
      'insurance_number',    pic.insurance_number,
      'provider',            ip.name,
      'plan_type',           INITCAP(pic.plan_type),
      'is_active',           pic.is_active,
      'is_verified',         pic.is_verified,
      'coverage_start',      TO_CHAR(pic.coverage_start_date, 'DD Mon YYYY'),
      'coverage_end',        TO_CHAR(pic.coverage_end_date, 'DD Mon YYYY'),
      'subscriber_type',     INITCAP(pic.subscriber_type),
      'employment_category', COALESCE(pic.employment_category, '—')
    ),
    'chart_data', NULL,
    'rows', (
      SELECT json_agg(json_build_object('field', t.field_name, 'value', t.field_value))
      FROM (VALUES
        ('Patient',              pat.first_name || ' ' || pat.last_name),
        ('Insurance Number',     pic.insurance_number),
        ('Provider',             ip.name),
        ('Plan Type',            INITCAP(pic.plan_type)),
        ('Status',               CASE WHEN pic.is_active THEN 'Active' ELSE 'Inactive' END),
        ('Verified',             CASE WHEN pic.is_verified THEN 'Yes' ELSE 'No' END),
        ('Coverage Start',       TO_CHAR(pic.coverage_start_date, 'DD Mon YYYY')),
        ('Coverage End',         TO_CHAR(pic.coverage_end_date, 'DD Mon YYYY')),
        ('Subscriber Type',      INITCAP(pic.subscriber_type)),
        ('Employment Category',  COALESCE(pic.employment_category, '—'))
      ) AS t(field_name, field_value)
    )
  )
  INTO v_result
  FROM patients pat
  JOIN patient_insurance_coverage pic ON pic.patient_id = pat.id AND pic.is_active = TRUE
  JOIN insurance_providers ip ON ip.id = pic.provider_id
  WHERE pat.id = p_patient_id;

  RETURN v_result;
END;
$function$;