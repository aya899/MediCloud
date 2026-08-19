-- =============================================================================
-- Function: public.get_my_insurance_benefits
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_my_insurance_benefits()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
  v_coverage RECORD;
  v_provider RECORD;
  v_benefits JSONB;
  v_dependents JSONB;
BEGIN
  --Get patient's coverage
  SELECT * INTO v_coverage
  FROM patient_insurance_coverage
  WHERE patient_id = auth.uid() AND is_active = TRUE;

  --Check if has insurance
  IF v_coverage IS NULL THEN
    RETURN jsonb_build_object(
      'has_insurance', FALSE,
      'message', 'No health insurance registered'
    );
  END IF;

  --Check if expired
  IF v_coverage.coverage_end_date IS NOT NULL 
     AND v_coverage.coverage_end_date < CURRENT_DATE THEN
    RETURN jsonb_build_object(
      'has_insurance', FALSE,
      'message', 'Insurance coverage expired',
      'expired_on', v_coverage.coverage_end_date
    );
  END IF;

  --Get provider info
  SELECT * INTO v_provider
  FROM insurance_providers
  WHERE id = v_coverage.provider_id;

  --Get benefits for this plan type
  SELECT jsonb_agg(jsonb_build_object(
    'benefit_id', ib.benefit_id,
    'benefit_name', ib.benefit_name,
    'category', ib.benefit_category,
    'coverage_percentage', pbc.coverage_percentage,
    'max_amount', ib.max_coverage_amount,
    'annual_limit', ib.annual_limit,
    'requires_preauth', ib.requires_preauthorization
  ))
  INTO v_benefits
  FROM plan_benefit_coverage pbc
  JOIN insurance_benefits ib ON ib.benefit_id = pbc.benefit_id
  WHERE pbc.plan_type = v_coverage.plan_type
    AND pbc.is_included = TRUE
    AND ib.is_active = TRUE;

  --  Get dependents if primary subscriber
  IF v_coverage.subscriber_type = 'primary' THEN
    SELECT jsonb_agg(jsonb_build_object(
      'patient_id', pic.patient_id,
      'name', p.first_name || ' ' || p.last_name,
      'type', pic.subscriber_type
    ))
    INTO v_dependents
    FROM patient_insurance_coverage pic
    JOIN patients p ON p.id = pic.patient_id
    WHERE pic.primary_subscriber_id = auth.uid() 
      AND pic.is_active = TRUE;
  END IF;

  RETURN jsonb_build_object(
    'has_insurance', TRUE,
    'insurance_number', v_coverage.insurance_number,
    'subscriber_type', v_coverage.subscriber_type,
    'plan_type', v_coverage.plan_type,
    'employment_category', v_coverage.employment_category,
    'coverage_start', v_coverage.coverage_start_date,
    'coverage_end', v_coverage.coverage_end_date,
    'is_verified', v_coverage.is_verified,
    'provider_name', COALESCE(v_provider.name, 'Unknown'),
    'dependents', COALESCE(v_dependents, '[]'::jsonb),
    'benefits', COALESCE(v_benefits, '[]'::jsonb)
  );
END;
$function$;