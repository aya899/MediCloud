-- =============================================================================
-- Function: public.get_patient_active_visit
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_patient_active_visit(p_patient_id uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_doctor_id UUID;
    v_visit RECORD;
    v_ambulance RECORD;
    v_timeline JSON;
BEGIN
    v_doctor_id := auth.uid();
    IF v_doctor_id IS NULL THEN
        RETURN json_build_object('success', false, 'error', 'Authentication required');
    END IF;

    -- Verify doctor is assigned to this patient
    -- (OR has PIN-based access)
    IF NOT EXISTS (
        SELECT 1 FROM patients
        WHERE id = p_patient_id AND assigned_doctor_id = v_doctor_id
    ) AND NOT EXISTS (
        SELECT 1 FROM doctor_patient_access
        WHERE doctor_id = v_doctor_id
          AND patient_id = p_patient_id
          AND expires_at > NOW()
    ) THEN
        RETURN json_build_object('success', false, 'error', 'Not authorized to view this patient');
    END IF;

    -- Find active visit
    SELECT hv.visit_id, hv.status, hv.hospital_id, hv.created_at,
           hv.discharge_summary,
           h.name AS hospital_name, h.address AS hospital_address,
           h.phone AS hospital_phone,
           p.first_name AS patient_first_name, p.last_name AS patient_last_name
    INTO v_visit
    FROM hospital_visits hv
    JOIN hospitals h ON h.hospital_id = hv.hospital_id
    JOIN patients p ON p.id = hv.patient_id
    WHERE hv.patient_id = p_patient_id
      AND hv.status NOT IN ('discharged', 'admitted_inpatient', 'transferred', 'cancelled')
    ORDER BY hv.created_at DESC
    LIMIT 1;

    IF v_visit IS NULL THEN
        RETURN json_build_object(
            'success', true,
            'has_active_visit', false
        );
    END IF;

    -- Get ambulance data
    SELECT dispatch_id, patient_lat, patient_lng,
           hospital_lat, hospital_lng,
           current_lat, current_lng,
           speed, heading, eta_minutes, distance_remaining_km,
           phase, tracking_token
    INTO v_ambulance
    FROM ambulance_dispatches
    WHERE visit_id = v_visit.visit_id
    ORDER BY created_at DESC LIMIT 1;

    -- Get timeline
    SELECT COALESCE(json_agg(
        json_build_object(
            'status', vsh.new_status,
            'notes', vsh.notes,
            'timestamp', vsh.created_at
        ) ORDER BY vsh.created_at ASC
    ), '[]'::json) INTO v_timeline
    FROM visit_status_history vsh
    WHERE vsh.visit_id = v_visit.visit_id;

    RETURN json_build_object(
        'success', true,
        'has_active_visit', true,
        'visit', json_build_object(
            'visit_id', v_visit.visit_id,
            'status', v_visit.status,
            'created_at', v_visit.created_at,
            'patient', json_build_object(
                'first_name', v_visit.patient_first_name,
                'last_name', v_visit.patient_last_name
            ),
            'hospital', json_build_object(
                'hospital_id', v_visit.hospital_id,
                'name', v_visit.hospital_name,
                'address', v_visit.hospital_address,
                'phone', v_visit.hospital_phone
            )
        ),
        'ambulance', CASE WHEN v_ambulance IS NOT NULL THEN json_build_object(
            'dispatch_id', v_ambulance.dispatch_id,
            'patient_lat', v_ambulance.patient_lat,
            'patient_lng', v_ambulance.patient_lng,
            'hospital_lat', v_ambulance.hospital_lat,
            'hospital_lng', v_ambulance.hospital_lng,
            'current_lat', v_ambulance.current_lat,
            'current_lng', v_ambulance.current_lng,
            'speed', v_ambulance.speed,
            'heading', v_ambulance.heading,
            'eta_minutes', v_ambulance.eta_minutes,
            'distance_remaining_km', v_ambulance.distance_remaining_km,
            'phase', v_ambulance.phase
        ) ELSE NULL END,
        'timeline', v_timeline
    );
END;
$function$;