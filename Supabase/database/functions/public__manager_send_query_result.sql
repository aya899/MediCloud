-- =============================================================================
-- Function: public.manager_send_query_result
-- =============================================================================

CREATE OR REPLACE FUNCTION public.manager_send_query_result(p_query_code text, p_query_title text, p_payload jsonb, p_parameters jsonb, p_role text, p_recipient_ids text[], p_message text DEFAULT NULL::text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_manager_id  UUID;
    v_recipient   TEXT;
    v_share_id    UUID;
    v_inserted    INT := 0;
    v_failed      INT := 0;
    v_errors      JSONB := '[]'::jsonb;
    v_err_msg     TEXT;
BEGIN
    IF NOT public.is_manager() THEN
        RETURN json_build_object('success', FALSE, 'error', 'unauthorized',
            'message', 'Only Health Analytics Managers can run this query.');
    END IF;

    -- 🔧 NORMALIZE: accept 'Patient', 'PATIENT', 'patient' — all become 'patient'
    p_role := LOWER(TRIM(p_role));

    IF p_role NOT IN ('patient', 'doctor', 'hospital') THEN
        RETURN json_build_object('success', FALSE, 'error', 'invalid_role',
            'message', 'Role must be one of: patient, doctor, hospital. Got: ' || COALESCE(p_role, 'NULL'));
    END IF;

    IF p_recipient_ids IS NULL OR array_length(p_recipient_ids, 1) IS NULL THEN
        RETURN json_build_object('success', FALSE, 'error', 'no_recipients',
            'message', 'At least one recipient must be selected.');
    END IF;

    IF p_query_code IS NULL OR p_query_title IS NULL OR p_payload IS NULL THEN
        RETURN json_build_object('success', FALSE, 'error', 'invalid_input',
            'message', 'Query code, title, and payload are required.');
    END IF;

    v_manager_id := auth.uid();

    FOREACH v_recipient IN ARRAY p_recipient_ids LOOP
        BEGIN
            -- Validate recipient exists
            IF p_role = 'patient' THEN
                IF NOT EXISTS (SELECT 1 FROM public.patients WHERE id = v_recipient::uuid) THEN
                    v_failed := v_failed + 1;
                    v_errors := v_errors || jsonb_build_object('recipient', v_recipient, 'error', 'recipient_not_found');
                    CONTINUE;
                END IF;
            ELSIF p_role = 'doctor' THEN
                IF NOT EXISTS (SELECT 1 FROM public.doctors WHERE doctor_id = v_recipient::uuid) THEN
                    v_failed := v_failed + 1;
                    v_errors := v_errors || jsonb_build_object('recipient', v_recipient, 'error', 'recipient_not_found');
                    CONTINUE;
                END IF;
            ELSE
                IF NOT EXISTS (SELECT 1 FROM public.hospitals WHERE hospital_id = v_recipient) THEN
                    v_failed := v_failed + 1;
                    v_errors := v_errors || jsonb_build_object('recipient', v_recipient, 'error', 'recipient_not_found');
                    CONTINUE;
                END IF;
            END IF;

            -- Insert the share (source of truth)
            INSERT INTO public.shared_query_results (
                manager_id, query_code, query_title, query_payload,
                parameters, recipient_role, recipient_id, message
            )
            VALUES (
                v_manager_id, p_query_code, p_query_title, p_payload,
                p_parameters, p_role, v_recipient, p_message
            )
            RETURNING share_id INTO v_share_id;

            -- Try to create notification — nested block so notification failure
            -- doesn't roll back the share row
            BEGIN
                IF p_role = 'patient' THEN
                    INSERT INTO public.patient_notifications (
                        patient_id, notification_type, message
                    )
                    VALUES (
                        v_recipient::uuid,
                        'manager_share',
                        'The Health Analytics Manager shared a query result with you: ' || p_query_title
                    );
                ELSIF p_role = 'doctor' THEN
                    INSERT INTO public.doctor_notifications (
                        doctor_id, notification_type, title, message, reference_url
                    )
                    VALUES (
                        v_recipient::uuid,
                        'manager_share',
                        'New Query Result Shared',
                        'The Health Analytics Manager shared "' || p_query_title || '" with you.',
                        v_share_id::text
                    );
                ELSE
                    INSERT INTO public.hospital_notifications (
                        hospital_id, notification_type, title, message
                    )
                    VALUES (
                        v_recipient,
                        'manager_share',
                        'New Query Result Shared',
                        'The Health Analytics Manager shared "' || p_query_title || '" with you.'
                    );
                END IF;
            EXCEPTION WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS v_err_msg = MESSAGE_TEXT;
                v_errors := v_errors || jsonb_build_object(
                    'recipient',          v_recipient,
                    'share_created',      TRUE,
                    'notification_error', v_err_msg
                );
            END;

            v_inserted := v_inserted + 1;

        EXCEPTION WHEN OTHERS THEN
            GET STACKED DIAGNOSTICS v_err_msg = MESSAGE_TEXT;
            v_failed := v_failed + 1;
            v_errors := v_errors || jsonb_build_object(
                'recipient', v_recipient,
                'error',     v_err_msg
            );
        END;
    END LOOP;

    RETURN json_build_object(
        'success',  v_inserted > 0,
        'sent',     v_inserted,
        'failed',   v_failed,
        'total',    array_length(p_recipient_ids, 1),
        'errors',   v_errors,
        'message',  v_inserted::text || ' of ' || array_length(p_recipient_ids, 1)::text || 
                    ' recipients received the query result.'
    );
END;
$function$;