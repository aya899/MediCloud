-- =============================================================================
-- Function: public.get_patient_profile_for_doctor
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_patient_profile_for_doctor(p_patient_id uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_doctor_id UUID;
  v_profile   JSON;
  v_email     TEXT;
BEGIN
  -- Identify caller as a doctor
  SELECT doctor_id INTO v_doctor_id
  FROM doctors WHERE doctor_id = auth.uid();

  IF v_doctor_id IS NULL THEN
    RETURN json_build_object('success', false, 'error', 'Doctor not found');
  END IF;

  -- Make sure patient is assigned to this doctor
  IF NOT EXISTS (
    SELECT 1 FROM patients
    WHERE id = p_patient_id
      AND assigned_doctor_id = v_doctor_id
  ) THEN
    RETURN json_build_object('success', false, 'error', 'Patient not found or not assigned to you');
  END IF;

  -- Fetch email from auth.users
  SELECT email INTO v_email
  FROM auth.users
  WHERE id = p_patient_id;

  -- Build full profile
  SELECT json_build_object(

    -- Basic info
    'patientId', p.id,
    'firstName',   p.first_name,
    'lastName',    p.last_name,
    'nationalId',  p.national_id,
    'phone',       p.phone_number,
    'email',       v_email,
    'gender',      p.gender,
    'birthDate',   p.birth_date,
    'age',         DATE_PART('year', AGE(p.birth_date))::INT,
    'bloodType',   p.blood_type,

    -- Physical (no BMI)
    'height',      p.height,
    'weight',      p.weight,

    -- Chronic conditions
    'hasDiabetes',       p.has_diabetes,
    'hasHypertension',   p.has_hypertension,
    'isSmoker',          p.is_smoker,
    'cholesterolLevel',  p.cholesterol_level,
    'restingBpSystolic', p.resting_bp_systolic,

    -- Relatives
    'relatives', (
      SELECT COALESCE(json_agg(
        json_build_object(
          'relativeName',           r.relative_name,
          'relationshipToPatient',  r.relationship_to_patient,
          'relativePhone',          r.relative_phone,
          'relativeEmail',          r.relative_email
        )
        ORDER BY r.created_at ASC
      ), '[]'::JSON)
      FROM patient_relatives r
      WHERE r.patient_id = p.id
    ),

    -- Assigned hospital
    'hospital', json_build_object(
      'hospitalId', h.hospital_id,
      'name',       h.name,
      'phone',      h.phone,
      'city',       h.city
    ),

    -- Latest 3 lab results
    'recentLabResults', (
      SELECT COALESCE(json_agg(
        json_build_object(
          'resultId', r.id,
          'testName', t.name,
          'category', t.category,
          'pdfUrl',   r.pdf_url,
          'testedAt', r.tested_at
        )
        ORDER BY r.tested_at DESC
      ), '[]'::JSON)
      FROM lab_results r
      JOIN lab_test_types t ON t.id = r.test_type_id
      WHERE r.patient_id = p.id
      LIMIT 3
    ),

    -- Latest 2 care plans
    'recentCarePlans', (
      SELECT COALESCE(json_agg(
        json_build_object(
          'planId',    cp.id,
          'pdfUrl',    cp.pdf_url,
          'createdAt', cp.created_at
        )
        ORDER BY cp.created_at DESC
      ), '[]'::JSON)
      FROM care_plans cp
      WHERE cp.patient_id = p.id
        AND cp.doctor_id  = v_doctor_id
      LIMIT 2
    ),

    -- Summary counts
    'summary', json_build_object(
      'totalLabResults', (
        SELECT COUNT(*) FROM lab_results  WHERE patient_id = p.id
      ),
      'totalCarePlans',  (
        SELECT COUNT(*) FROM care_plans
        WHERE patient_id = p.id
          AND doctor_id  = v_doctor_id
      ),
      'totalRelatives',  (
        SELECT COUNT(*) FROM patient_relatives WHERE patient_id = p.id
      ),
      'pendingReports',  (
        SELECT COUNT(*) FROM medical_report_requests
        WHERE patient_id = p.id
          AND doctor_id  = v_doctor_id
          AND status::TEXT IN ('pending', 'processing')
      )
    )

  )
  INTO v_profile
  FROM patients p
  LEFT JOIN hospitals h ON h.hospital_id = p.assigned_hospital_id
  WHERE p.id = p_patient_id;

  RETURN json_build_object(
    'success', true,
    'profile', v_profile
  );
END;
$function$;