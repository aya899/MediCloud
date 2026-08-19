-- =============================================================================
-- View: public.doctor_emergency_dashboard
-- =============================================================================

CREATE OR REPLACE VIEW public.doctor_emergency_dashboard AS
SELECT session_id,
    reading_id,
    patient_id,
    patient_name,
    trigger_source,
    current_status,
    patient_declined_chat,
    severity_level,
    live_hr,
    live_spo2,
    symptoms_summary,
    device_health,
    chatbot_started,
    started_at,
    assigned_doctor_id,
    assigned_hospital_id
   FROM ( SELECT s.session_id,
            r.id AS reading_id,
            p.id AS patient_id,
            (p.first_name || ' '::text) || p.last_name AS patient_name,
            COALESCE(s.trigger_source, 'wearable'::text) AS trigger_source,
                CASE
                    WHEN s.status = 'emergency_stop'::session_status THEN 'AI EMERGENCY STOP'::text
                    WHEN s.status = 'cancelled'::session_status THEN 'PATIENT DECLINED'::text
                    WHEN s.status = 'in_progress'::session_status THEN 'IN ASSESSMENT'::text
                    WHEN s.status = 'awaiting_ai'::session_status THEN 'AWAITING AI'::text
                    WHEN s.session_id IS NULL THEN 'AWAITING PATIENT'::text
                    ELSE 'AWAITING PATIENT'::text
                END AS current_status,
                CASE
                    WHEN s.status = 'cancelled'::session_status THEN true
                    ELSE false
                END AS patient_declined_chat,
                CASE
                    WHEN r.reading_status IS NOT NULL THEN r.reading_status::text
                    ELSE 'unknown'::text
                END AS severity_level,
            r.heart_rate AS live_hr,
            r.blood_oxygen AS live_spo2,
            s.symptoms_summary,
                CASE
                    WHEN w.device_id IS NULL THEN 'No Device'::text
                    WHEN w.status = 'offline'::device_status OR w.last_sync_at < (now() - '00:05:00'::interval) THEN 'Offline'::text
                    ELSE 'Active'::text
                END AS device_health,
            (EXISTS ( SELECT 1
                   FROM session_responses sr
                  WHERE sr.session_id = s.session_id)) AS chatbot_started,
            COALESCE(s.started_at, r.created_at) AS started_at,
            p.assigned_doctor_id,
            p.assigned_hospital_id,
                CASE
                    WHEN s.status = 'emergency_stop'::session_status THEN 1
                    WHEN r.reading_status = 'critical'::health_status THEN 2
                    WHEN s.status = 'cancelled'::session_status THEN 3
                    ELSE 4
                END AS priority_score
           FROM patients p
             JOIN heart_health_readings r ON r.patient_id = p.id AND (r.reading_status = ANY (ARRAY['critical'::health_status, 'warning'::health_status])) AND r.is_acknowledged = false
             LEFT JOIN diagnostic_sessions s ON s.trigger_reading_id = r.id AND s.status <> 'completed'::session_status AND s.doctor_decision IS NULL
             LEFT JOIN wearable_devices w ON w.patient_id = p.id
          WHERE p.assigned_doctor_id = auth.uid() AND (s.session_id IS NULL OR s.doctor_decision IS NULL)
        UNION ALL
         SELECT s.session_id,
            NULL::bigint AS reading_id,
            p.id AS patient_id,
            (p.first_name || ' '::text) || p.last_name AS patient_name,
            'manual'::text AS trigger_source,
                CASE
                    WHEN s.status = 'emergency_stop'::session_status THEN 'AI EMERGENCY STOP'::text
                    WHEN s.status = 'in_progress'::session_status THEN 'ACTIVE CHAT'::text
                    WHEN s.status = 'awaiting_ai'::session_status THEN 'AWAITING AI'::text
                    ELSE 'ACTIVE CHAT'::text
                END AS current_status,
            false AS patient_declined_chat,
            COALESCE(s.overall_severity::text, 'critical'::text) AS severity_level,
            NULL::integer AS live_hr,
            NULL::integer AS live_spo2,
            s.symptoms_summary,
                CASE
                    WHEN w.device_id IS NULL THEN 'No Device'::text
                    WHEN w.status = 'offline'::device_status OR w.last_sync_at < (now() - '00:05:00'::interval) THEN 'Offline'::text
                    ELSE 'Active'::text
                END AS device_health,
            true AS chatbot_started,
            s.started_at,
            p.assigned_doctor_id,
            p.assigned_hospital_id,
                CASE
                    WHEN s.status = 'emergency_stop'::session_status THEN 1
                    WHEN s.overall_severity = 'critical'::severity_level THEN 2
                    ELSE 4
                END AS priority_score
           FROM diagnostic_sessions s
             JOIN patients p ON s.patient_id = p.id
             LEFT JOIN wearable_devices w ON w.patient_id = p.id
          WHERE p.assigned_doctor_id = auth.uid() AND s.trigger_source = 'manual'::text AND s.overall_severity = 'critical'::severity_level AND (s.status = ANY (ARRAY['in_progress'::session_status, 'emergency_stop'::session_status, 'awaiting_ai'::session_status])) AND s.doctor_notes IS NULL AND s.doctor_decision IS NULL) inbound_events
  ORDER BY priority_score, started_at DESC;