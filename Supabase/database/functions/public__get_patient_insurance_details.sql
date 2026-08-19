-- =============================================================================
-- Function: public.get_patient_insurance_details
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_patient_insurance_details(p_patient_id uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_hospital_id TEXT;
  v_result      JSON;
BEGIN
  SELECT hospital_id INTO v_hospital_id
  FROM hospitals WHERE auth_id = auth.uid();

  IF v_hospital_id IS NULL THEN
    RETURN json_build_object('success', false, 'error', 'Hospital not found');
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM patients
    WHERE id                   = p_patient_id
      AND assigned_hospital_id = v_hospital_id
  ) THEN
    RETURN json_build_object('success', false, 'error', 'Patient not found or not assigned to this hospital');
  END IF;

  SELECT json_build_object(
    'patientId',  p.id,
    'firstName',  p.first_name,
    'lastName',   p.last_name,
    'hasInsurance', pic.coverage_id IS NOT NULL,

    'coverage', CASE
      WHEN pic.coverage_id IS NOT NULL THEN json_build_object(
        'coverageId',         pic.coverage_id,
        'insuranceNumber',    pic.insurance_number,
        'subscriberType',     pic.subscriber_type,
        'planType',           pic.plan_type,
        'employmentCategory', pic.employment_category,
        'coverageStartDate',  pic.coverage_start_date,
        'coverageEndDate',    pic.coverage_end_date,
        'isActive',           pic.is_active,
        'isVerified',         pic.is_verified,
        'verifiedAt',         pic.verified_at
      )
      ELSE NULL
    END,

    'provider', CASE
      WHEN ip.id IS NOT NULL THEN json_build_object(
        'providerId',   ip.id,
        'name',         ip.name,
        'providerCode', ip.provider_code,
        'contactEmail', ip.contact_email,
        'contactPhone', ip.contact_phone,
        'address',      ip.address
      )
      ELSE NULL
    END,

    'benefits', (
      SELECT COALESCE(json_agg(
        json_build_object(
          'benefitId',                ib.benefit_id,
          'benefitName',              ib.benefit_name,
          'benefitCategory',          ib.benefit_category,
          'coveragePercentage',       ib.coverage_percentage,
          'maxCoverageAmount',        ib.max_coverage_amount,
          'annualLimit',              ib.annual_limit,
          'waitingPeriodDays',        ib.waiting_period_days,
          'requiresPreauthorization', ib.requires_preauthorization,
          'description',              ib.description,
          'externalId',               ib.external_id
        )
        ORDER BY ib.benefit_category, ib.benefit_name
      ), '[]'::JSON)
      FROM insurance_benefits ib
      WHERE ib.provider_id = pic.provider_id
        AND ib.is_active   = true
    )
  )
  INTO v_result
  FROM patients p
  LEFT JOIN patient_insurance_coverage pic
    ON  pic.patient_id = p.id
    AND pic.is_active  = true
  LEFT JOIN insurance_providers ip
    ON ip.id = pic.provider_id
  WHERE p.id = p_patient_id;

  IF v_result IS NULL THEN
    RETURN json_build_object('success', false, 'error', 'Patient not found');
  END IF;

  RETURN json_build_object('success', true, 'insurance', v_result);
END;
$function$;