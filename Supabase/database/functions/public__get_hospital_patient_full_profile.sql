-- =============================================================================
-- Function: public.get_hospital_patient_full_profile
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_hospital_patient_full_profile(p_patient_id uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_hospital_id TEXT;
  v_profile     JSON;
  v_email       TEXT;
BEGIN
  SELECT hospital_id INTO v_hospital_id
  FROM hospitals WHERE auth_id = auth.uid();

  IF v_hospital_id IS NULL THEN
    RETURN json_build_object('success', false, 'error', 'Hospital not found');
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM patients
    WHERE id                 = p_patient_id
      AND assigned_hospital_id = v_hospital_id
  ) THEN
    RETURN json_build_object('success', false, 'error', 'Patient not found or not assigned to this hospital');
  END IF;

  SELECT email INTO v_email
  FROM auth.users WHERE id = p_patient_id;

  SELECT json_build_object(
    'patientId',            p.id,
    'firstName',            p.first_name,
    'lastName',             p.last_name,
    'photoUrl',             p.photo_url,
    'email',                v_email,
    'phoneNumber',          p.phone_number,
    'nationalId',           p.national_id,

    'emergencyContactInfo', (
      SELECT pr.relative_phone
      FROM patient_relatives pr
      WHERE pr.patient_id = p.id
      LIMIT 1
     ),
    'gender',               p.gender,
    'birthDate',            p.birth_date,
    'height',               p.height,
    'weight',               p.weight,
    'bloodType',            p.blood_type,
    'hasDiabetes',          p.has_diabetes,
    'hasHypertension',      p.has_hypertension,
    'isSmoker',             p.is_smoker,
    'cholesterolLevel',     p.cholesterol_level,
    'restingBpSystolic',    p.resting_bp_systolic,
    'isInsuranceVerified',  p.is_insurance_verified,

    'assignedDoctor', CASE
      WHEN d.doctor_id IS NOT NULL THEN json_build_object(
        'doctorId',          d.doctor_id,
        'firstName',         d.first_name,
        'lastName',          d.last_name,
        'photoUrl',          d.photo_url,
        'email',             (SELECT email FROM auth.users WHERE id = d.doctor_id),
        'specialization',    sdl.specialization,
        'yearsOfExperience', sdl.years_of_experience,
        'performanceScore',  sdl.performance_score
      )
      ELSE NULL
    END,

    'summary', json_build_object(
      'labResultsCount', (
        SELECT COUNT(*) FROM lab_results
        WHERE patient_id  = p.id
          AND hospital_id = v_hospital_id
      ),
      'carePlansCount', (
        SELECT COUNT(*) FROM care_plans
        WHERE patient_id = p.id
      ),
      'pendingReports', (
        SELECT COUNT(*) FROM medical_report_requests
        WHERE patient_id  = p.id
          AND hospital_id = v_hospital_id
          AND status::TEXT IN ('pending', 'processing')
      )
    )
  )
  INTO v_profile
  FROM patients p
  LEFT JOIN doctors d
    ON d.doctor_id = p.assigned_doctor_id
  LEFT JOIN syndicate_doctors_list sdl
    ON sdl.syndicate_number = d.syndicate_number
  WHERE p.id = p_patient_id;

  RETURN json_build_object('success', true, 'profile', v_profile);
END;
$function$;