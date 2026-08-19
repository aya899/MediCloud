-- =============================================================================
-- Function: public.get_patient_home
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_patient_home()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_patient_id            UUID;
    v_first_name            TEXT;
    v_last_name             TEXT;
    v_gender                TEXT;
    v_assigned_hospital     TEXT;
    v_assigned_doctor       UUID;
    v_state                 TEXT;
    v_pending_hospital_req  UUID;
    v_pending_doctor_req    UUID;
BEGIN
    v_patient_id := auth.uid();
    -- Patient core data
    SELECT p.first_name, p.last_name, p.gender,p.assigned_hospital_id, p.assigned_doctor_id
    INTO v_first_name, v_last_name, v_gender,v_assigned_hospital, v_assigned_doctor
    FROM patients p
    WHERE p.id = v_patient_id;  -- JWT extracts user ID

    IF v_first_name IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Patient not found');
    END IF;

    -- Check pending requests
    SELECT request_id INTO v_pending_hospital_req
    FROM hospital_join_requests
    WHERE patient_id = v_patient_id AND status = 'pending'
    ORDER BY created_at DESC LIMIT 1;

    SELECT request_id INTO v_pending_doctor_req
    FROM doctor_followup_requests
    WHERE patient_id = v_patient_id AND status = 'pending'
    ORDER BY created_at DESC LIMIT 1;

    -- Determine state
    IF v_assigned_hospital IS NULL AND v_pending_hospital_req IS NULL THEN
        v_state := 'no_hospital';
    ELSIF v_assigned_hospital IS NULL THEN
        v_state := 'hospital_pending';
    ELSIF v_assigned_doctor IS NULL AND v_pending_doctor_req IS NULL THEN
        v_state := 'hospital_assigned';
    ELSIF v_assigned_doctor IS NULL THEN
        v_state := 'doctor_pending';
    ELSE
        v_state := 'fully_assigned';
    END IF;

    -- Build home screen
    RETURN json_build_object(
        'success', true,
        'state', v_state,

        -- Greeting section
        'patient', json_build_object(
            'first_name', v_first_name,
            'last_name', v_last_name,
            'gender', v_gender,
            'photo_url', (SELECT photo_url FROM patients WHERE id = v_patient_id)
        ),

        -- Heart rate card
        'latest_reading', (
            SELECT json_build_object(
                'heart_rate', hhr.heart_rate,
                'blood_oxygen', hhr.blood_oxygen,
                'reading_status', hhr.reading_status,
                'recorded_at', hhr.created_at
            )
            FROM heart_health_readings hhr
            WHERE hhr.patient_id = v_patient_id
            ORDER BY hhr.created_at DESC
            LIMIT 1
        ),
        -- Today's step count
        'latest_steps', (
            SELECT json_build_object(
                'step_count', sc.step_count,
                'recorded_date', sc.recorded_date,
                'updated_at', sc.updated_at
            )
            FROM step_counts sc
            WHERE sc.patient_id = v_patient_id
            AND sc.recorded_date = CURRENT_DATE
            ORDER BY sc.updated_at DESC
            LIMIT 1
        ),

        -- Wearable device
        'device', (
            SELECT json_build_object(
                'device_id', wd.device_id,
                'device_name', wd.device_name,
                'status', wd.status,
                'manufacturer', wd.manufacturer,
                'model_number', wd.model_number,
                'last_sync_at', wd.last_sync_at
            )
            FROM wearable_devices wd
            WHERE wd.patient_id = v_patient_id
            ORDER BY wd.last_sync_at DESC NULLS LAST
            LIMIT 1
        ),

        -- My hospital
        'my_hospital', (
            SELECT json_build_object(
                'hospital_id', h.hospital_id,
                'name', h.name,
                'address', COALESCE(h.address, ''),
                'city', COALESCE(h.city, ''),
                'phone', COALESCE(h.phone, ''),
                'email', COALESCE(h.email, ''),
                'logo_url', h.logo_url,
                'description', COALESCE(h.description, ''),
                'location_url', COALESCE(h.location_url, '')
            )
            FROM hospitals h
            WHERE h.hospital_id = v_assigned_hospital
        ),

        -- My doctor
        'my_doctor', (
            SELECT json_build_object(
                'doctor_id', d.doctor_id,
                'name', d.first_name || ' ' || d.last_name,
                'photo_url', d.photo_url,
                'gender', d.gender,
                'bio', COALESCE(d.bio, ''),
                'working_days', COALESCE(d.working_days, 'Sunday - Thursday'),
                'working_hours', COALESCE(
                    to_char(d.working_hours_start, 'HH12:MI AM') || ' - ' ||
                    to_char(d.working_hours_end, 'HH12:MI AM'),
                    'Not specified'
                ),
                'specialization', COALESCE(s.specialization, 'General'),
                'years_of_experience', COALESCE(s.years_of_experience, 0),
                'performance_score', s.performance_score,
                'hospital_name', COALESCE(h.name, '')
            )
            FROM doctors d
            LEFT JOIN syndicate_doctors_list s
                ON d.syndicate_number = s.syndicate_number
            LEFT JOIN hospitals h
                ON d.hospital_id = h.hospital_id
            WHERE d.doctor_id = v_assigned_doctor
        ),

        -- Pending requests
        'pending_requests', json_build_object(
            'hospital', (
                SELECT json_build_object(
                    'request_id', hjr.request_id,
                    'hospital_id', hjr.hospital_id,
                    'hospital_name', h.name,
                    'hospital_logo', h.logo_url,
                    'hospital_city', COALESCE(h.city, ''),
                    'hospital_address', COALESCE(h.address, ''),
                    'created_at', hjr.created_at
                )
                FROM hospital_join_requests hjr
                JOIN hospitals h ON hjr.hospital_id = h.hospital_id
                WHERE hjr.request_id = v_pending_hospital_req
            ),
            'doctor', (
                SELECT json_build_object(
                    'request_id', dfr.request_id,
                    'doctor_id', dfr.doctor_id,
                    'doctor_name', d.first_name || ' ' || d.last_name,
                    'doctor_photo', d.photo_url,
                    'specialization', COALESCE(s.specialization, 'General'),
                    'hospital_name', COALESCE(h.name, ''),
                    'created_at', dfr.created_at
                )
                FROM doctor_followup_requests dfr
                JOIN doctors d ON dfr.doctor_id = d.doctor_id
                LEFT JOIN syndicate_doctors_list s
                    ON d.syndicate_number = s.syndicate_number
                LEFT JOIN hospitals h
                    ON d.hospital_id = h.hospital_id
                WHERE dfr.request_id = v_pending_doctor_req
            )
        ),

        -- Recommended hospitals (excludes assigned + pending)
        'recommended_hospitals', (
            SELECT COALESCE(json_agg(t), '[]'::json)
            FROM (
                SELECT
                    h.hospital_id,
                    h.name,
                    COALESCE(h.address, '') AS address,
                    COALESCE(h.city, '') AS city,
                    h.logo_url,
                    COALESCE(h.description, '') AS description,
                    COALESCE(h.location_url, '') AS location_url
                FROM hospitals h
                WHERE h.hospital_id != COALESCE(v_assigned_hospital, '__none__')
                  AND h.hospital_id NOT IN (
                      SELECT hjr2.hospital_id
                      FROM hospital_join_requests hjr2
                      WHERE hjr2.patient_id = v_patient_id
                        AND hjr2.status = 'pending'
                  )
                ORDER BY h.name
                LIMIT 5
            ) t
        ),

        -- Recommended doctors
        'recommended_doctors', (
            SELECT COALESCE(json_agg(t), '[]'::json)
            FROM (
                SELECT
                    d.doctor_id,
                    d.first_name || ' ' || d.last_name AS name,
                    d.photo_url,
                    d.gender,
                    COALESCE(s.specialization, 'General') AS specialization,
                    COALESCE(s.years_of_experience, 0) AS years_of_experience,
                    s.performance_score,
                    d.hospital_id,
                    COALESCE(h.name, '') AS hospital_name
                FROM doctors d
                LEFT JOIN syndicate_doctors_list s
                    ON d.syndicate_number = s.syndicate_number
                LEFT JOIN hospitals h
                    ON d.hospital_id = h.hospital_id
                WHERE d.status = 'active'
                  AND (
                      v_assigned_hospital IS NULL
                      OR d.hospital_id = v_assigned_hospital
                  )
                  AND d.doctor_id != COALESCE(v_assigned_doctor, '00000000-0000-0000-0000-000000000000')
                  AND d.doctor_id NOT IN (
                      SELECT dfr2.doctor_id
                      FROM doctor_followup_requests dfr2
                      WHERE dfr2.patient_id = v_patient_id
                        AND dfr2.status = 'pending'
                  )
                ORDER BY s.performance_score DESC NULLS LAST,
                         d.first_name
                LIMIT 5
            ) t
        ),

        -- Unread notifications count
        'unread_notifications', (
            SELECT COUNT(*)::int
            FROM patient_notifications
            WHERE patient_id = v_patient_id
              AND is_read = false
        )
    );
END;

$function$;