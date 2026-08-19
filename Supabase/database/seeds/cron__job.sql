-- =============================================================================
-- Seed data: cron.job
-- =============================================================================

INSERT INTO cron.job ("jobid", "schedule", "command", "nodename", "nodeport", "database", "username", "active", "jobname") VALUES (276, '0 0 1 1,3,5,7,9,11 *', 'SELECT public.job_patient_full_report()', 'localhost', 5432, 'postgres', 'postgres', TRUE, 'medicloud-patient-full-report');
INSERT INTO cron.job ("jobid", "schedule", "command", "nodename", "nodeport", "database", "username", "active", "jobname") VALUES (277, '0 0 1 * *', 'SELECT public.job_wearable_dashboard()', 'localhost', 5432, 'postgres', 'postgres', TRUE, 'medicloud-wearable-dashboard');
INSERT INTO cron.job ("jobid", "schedule", "command", "nodename", "nodeport", "database", "username", "active", "jobname") VALUES (279, '0 0 * * 0', 'SELECT public.job_weekly_connectivity()', 'localhost', 5432, 'postgres', 'postgres', TRUE, 'medicloud-weekly-connectivity');
INSERT INTO cron.job ("jobid", "schedule", "command", "nodename", "nodeport", "database", "username", "active", "jobname") VALUES (281, '0 0 * * 0', 'SELECT public.job_patient_progress_report()', 'localhost', 5432, 'postgres', 'postgres', TRUE, 'medicloud-patient-progress');
INSERT INTO cron.job ("jobid", "schedule", "command", "nodename", "nodeport", "database", "username", "active", "jobname") VALUES (282, '0 0 1 1,4,7,10 *', 'SELECT public.job_population_health_report()', 'localhost', 5432, 'postgres', 'postgres', TRUE, 'medicloud-population-health-report');
INSERT INTO cron.job ("jobid", "schedule", "command", "nodename", "nodeport", "database", "username", "active", "jobname") VALUES (284, '0 0 1 1,4,7,10 *', 'SELECT public.job_insurance_report()', 'localhost', 5432, 'postgres', 'postgres', TRUE, 'medicloud-insurance-report');
INSERT INTO cron.job ("jobid", "schedule", "command", "nodename", "nodeport", "database", "username", "active", "jobname") VALUES (293, '0 6 * * *', '
  SELECT net.http_post(
    url := ''https://bbqgvoxvrojhcykbrvcn.supabase.co/functions/v1/report-doctor-emergency-log'',
    headers := jsonb_build_object(
      ''Content-Type'', ''application/json'', 
      ''Authorization'', ''Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJicWd2b3h2cm9qaGN5a2JydmNuIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njg4NDQ4OTEsImV4cCI6MjA4NDQyMDg5MX0.SV4Ki7OU3Z-7jyqOQ51cAGxBLQU77u43vovrALqcASU''
    ),
    body := ''{}''
  );
  ', 'localhost', 5432, 'postgres', 'postgres', TRUE, 'daily-doctor-emergency-log');
INSERT INTO cron.job ("jobid", "schedule", "command", "nodename", "nodeport", "database", "username", "active", "jobname") VALUES (294, '0 5 * * *', '
  SELECT net.http_post(
    url := ''https://bbqgvoxvrojhcykbrvcn.supabase.co/functions/v1/report-hospital-ops'',
    headers := jsonb_build_object(
      ''Content-Type'', ''application/json'', 
      ''Authorization'', ''Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJicWd2b3h2cm9qaGN5a2JydmNuIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njg4NDQ4OTEsImV4cCI6MjA4NDQyMDg5MX0.SV4Ki7OU3Z-7jyqOQ51cAGxBLQU77u43vovrALqcASU''
    ),
    body := ''{}''
  );
  ', 'localhost', 5432, 'postgres', 'postgres', TRUE, 'daily-hospital-ops');
INSERT INTO cron.job ("jobid", "schedule", "command", "nodename", "nodeport", "database", "username", "active", "jobname") VALUES (296, '0 * * * *', ' SELECT public.cleanup_old_pairing_attempts(); ', 'localhost', 5432, 'postgres', 'postgres', TRUE, 'cleanup-pairing-attempts');
INSERT INTO cron.job ("jobid", "schedule", "command", "nodename", "nodeport", "database", "username", "active", "jobname") VALUES (297, '* * * * *', ' SELECT public.auto_regenerate_expired_pins(); ', 'localhost', 5432, 'postgres', 'postgres', TRUE, 'auto-regenerate-pins');
INSERT INTO cron.job ("jobid", "schedule", "command", "nodename", "nodeport", "database", "username", "active", "jobname") VALUES (298, '* * * * *', ' SELECT public.auto_offline_stale_devices(); ', 'localhost', 5432, 'postgres', 'postgres', TRUE, 'auto-offline-stale-devices');
INSERT INTO cron.job ("jobid", "schedule", "command", "nodename", "nodeport", "database", "username", "active", "jobname") VALUES (285, '0 5 * * *', '
  SELECT net.http_post(
    url := ''https://bbqgvoxvrojhcykbrvcn.supabase.co/functions/v1/report-emergency-alert'',
    headers := jsonb_build_object(
      ''Content-Type'', ''application/json'', 
      ''Authorization'', ''Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJicWd2b3h2cm9qaGN5a2JydmNuIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njg4NDQ4OTEsImV4cCI6MjA4NDQyMDg5MX0.SV4Ki7OU3Z-7jyqOQ51cAGxBLQU77u43vovrALqcASU''
    ),
    body := ''{}''
  );
  ', 'localhost', 5432, 'postgres', 'postgres', TRUE, 'daily-emergency-alert');
INSERT INTO cron.job ("jobid", "schedule", "command", "nodename", "nodeport", "database", "username", "active", "jobname") VALUES (287, '20 5 * * *', '
  SELECT net.http_post(
    url := ''https://bbqgvoxvrojhcykbrvcn.supabase.co/functions/v1/report-careplan-ack'',
    headers := jsonb_build_object(
      ''Content-Type'', ''application/json'', 
      ''Authorization'', ''Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJicWd2b3h2cm9qaGN5a2JydmNuIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njg4NDQ4OTEsImV4cCI6MjA4NDQyMDg5MX0.SV4Ki7OU3Z-7jyqOQ51cAGxBLQU77u43vovrALqcASU''
    ),
    body := ''{}''
  );
  ', 'localhost', 5432, 'postgres', 'postgres', TRUE, 'daily-care-plan-ack');
INSERT INTO cron.job ("jobid", "schedule", "command", "nodename", "nodeport", "database", "username", "active", "jobname") VALUES (288, '30 5 * * *', '
  SELECT net.http_post(
    url := ''https://bbqgvoxvrojhcykbrvcn.supabase.co/functions/v1/report-lab-result'',
    headers := jsonb_build_object(
      ''Content-Type'', ''application/json'', 
      ''Authorization'', ''Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJicWd2b3h2cm9qaGN5a2JydmNuIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njg4NDQ4OTEsImV4cCI6MjA4NDQyMDg5MX0.SV4Ki7OU3Z-7jyqOQ51cAGxBLQU77u43vovrALqcASU''
    ),
    body := ''{}''
  );
  ', 'localhost', 5432, 'postgres', 'postgres', TRUE, 'daily-lab-result');
INSERT INTO cron.job ("jobid", "schedule", "command", "nodename", "nodeport", "database", "username", "active", "jobname") VALUES (308, '0 8 * * *', '
  SELECT net.http_post(
    url := ''https://bbqgvoxvrojhcykbrvcn.supabase.co/functions/v1/send-daily-reports'',
    headers := jsonb_build_object(
      ''Content-Type'', ''application/json'', 
      ''Authorization'', ''Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJicWd2b3h2cm9qaGN5a2JydmNuIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njg4NDQ4OTEsImV4cCI6MjA4NDQyMDg5MX0.SV4Ki7OU3Z-7jyqOQ51cAGxBLQU77u43vovrALqcASU''
    ),
    body := ''{}''
  );
  ', 'localhost', 5432, 'postgres', 'postgres', TRUE, 'send-daily-patient-reports');
INSERT INTO cron.job ("jobid", "schedule", "command", "nodename", "nodeport", "database", "username", "active", "jobname") VALUES (295, '0 5 * * *', '
  SELECT net.http_post(
    url := ''https://bbqgvoxvrojhcykbrvcn.supabase.co/functions/v1/report-hospital-emergency-log'',
    headers := jsonb_build_object(
      ''Content-Type'', ''application/json'', 
      ''Authorization'', ''Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJicWd2b3h2cm9qaGN5a2JydmNuIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njg4NDQ4OTEsImV4cCI6MjA4NDQyMDg5MX0.SV4Ki7OU3Z-7jyqOQ51cAGxBLQU77u43vovrALqcASU''
    ),
    body := ''{}''
  );
  ', 'localhost', 5432, 'postgres', 'postgres', TRUE, 'daily-hospital-emergency-log');
INSERT INTO cron.job ("jobid", "schedule", "command", "nodename", "nodeport", "database", "username", "active", "jobname") VALUES (292, '0 7 * * *', '
  SELECT net.http_post(
    url := ''https://bbqgvoxvrojhcykbrvcn.supabase.co/functions/v1/report-insurance-claim'',
    headers := jsonb_build_object(
      ''Content-Type'', ''application/json'', 
      ''Authorization'', ''Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJicWd2b3h2cm9qaGN5a2JydmNuIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njg4NDQ4OTEsImV4cCI6MjA4NDQyMDg5MX0.SV4Ki7OU3Z-7jyqOQ51cAGxBLQU77u43vovrALqcASU''
    ),
    body := ''{}''
  );
  ', 'localhost', 5432, 'postgres', 'postgres', TRUE, 'daily-insurance-claim');
INSERT INTO cron.job ("jobid", "schedule", "command", "nodename", "nodeport", "database", "username", "active", "jobname") VALUES (309, '0 0 1 * *', '
  SELECT net.http_post(
    url := ''https://bbqgvoxvrojhcykbrvcn.supabase.co/functions/v1/report-doctor-activity-audit-log'',
    headers := jsonb_build_object(
      ''Content-Type'', ''application/json'',
      ''Authorization'', ''Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJicWd2b3h2cm9qaGN5a2JydmNuIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njg4NDQ4OTEsImV4cCI6MjA4NDQyMDg5MX0.SV4Ki7OU3Z-7jyqOQ51cAGxBLQU77u43vovrALqcASU''
    ),
    body := ''{}''
  );
  ', 'localhost', 5432, 'postgres', 'postgres', TRUE, 'medicloud-doctor-activity-audit-log');
INSERT INTO cron.job ("jobid", "schedule", "command", "nodename", "nodeport", "database", "username", "active", "jobname") VALUES (278, '0 0 1 * *', 'SELECT public.job_local_health_report()', 'localhost', 5432, 'postgres', 'postgres', TRUE, 'medicloud-local-health-report');
INSERT INTO cron.job ("jobid", "schedule", "command", "nodename", "nodeport", "database", "username", "active", "jobname") VALUES (283, '0 0 * * 0', 'SELECT public.job_hospital_patient_statistics()', 'localhost', 5432, 'postgres', 'postgres', TRUE, 'medicloud-hospital-patient-statistics');
INSERT INTO cron.job ("jobid", "schedule", "command", "nodename", "nodeport", "database", "username", "active", "jobname") VALUES (280, '0 0 1 1,4,7,10 *', 'SELECT public.job_cardiovascular_report()', 'localhost', 5432, 'postgres', 'postgres', TRUE, 'medicloud-cardiovascular-report');
INSERT INTO cron.job ("jobid", "schedule", "command", "nodename", "nodeport", "database", "username", "active", "jobname") VALUES (314, '0 4 * * 1', '
  SELECT net.http_post(
    url     := ''https://bbqgvoxvrojhcykbrvcn.supabase.co/functions/v1/report-weekly-health-trend'',
    headers := jsonb_build_object(''Content-Type'', ''application/json'', ''Authorization'', ''Bearer '' || current_setting(''app.settings.service_role_key'', true)),
    body    := ''{}''::jsonb
  );
  ', 'localhost', 5432, 'postgres', 'postgres', TRUE, 'weekly-health-trend');
INSERT INTO cron.job ("jobid", "schedule", "command", "nodename", "nodeport", "database", "username", "active", "jobname") VALUES (315, '0 4 * * 1', '
  SELECT net.http_post(
    url     := ''https://bbqgvoxvrojhcykbrvcn.supabase.co/functions/v1/report-doctor-patient-panel'',
    headers := jsonb_build_object(''Content-Type'', ''application/json'', ''Authorization'', ''Bearer '' || current_setting(''app.settings.service_role_key'', true)),
    body    := ''{}''::jsonb
  );
  ', 'localhost', 5432, 'postgres', 'postgres', TRUE, 'doctor-patient-panel-summary');
INSERT INTO cron.job ("jobid", "schedule", "command", "nodename", "nodeport", "database", "username", "active", "jobname") VALUES (316, '0 4 * * 1', '
  SELECT net.http_post(
    url     := ''https://bbqgvoxvrojhcykbrvcn.supabase.co/functions/v1/report-wearable-connectivity-audit'',
    headers := jsonb_build_object(''Content-Type'', ''application/json'', ''Authorization'', ''Bearer '' || current_setting(''app.settings.service_role_key'', true)),
    body    := ''{}''::jsonb
  );
  ', 'localhost', 5432, 'postgres', 'postgres', TRUE, 'weekly-wearable-connectivity-audit');
INSERT INTO cron.job ("jobid", "schedule", "command", "nodename", "nodeport", "database", "username", "active", "jobname") VALUES (317, '0 4 1 * *', '
  SELECT net.http_post(
    url     := ''https://bbqgvoxvrojhcykbrvcn.supabase.co/functions/v1/report-insurance-coverage-confirmation'',
    headers := jsonb_build_object(''Content-Type'', ''application/json'', ''Authorization'', ''Bearer '' || current_setting(''app.settings.service_role_key'', true)),
    body    := ''{}''::jsonb
  );
  ', 'localhost', 5432, 'postgres', 'postgres', TRUE, 'insurance-coverage-confirmation');
INSERT INTO cron.job ("jobid", "schedule", "command", "nodename", "nodeport", "database", "username", "active", "jobname") VALUES (318, '0 4 1 * *', '
  SELECT net.http_post(
    url     := ''https://bbqgvoxvrojhcykbrvcn.supabase.co/functions/v1/report-patient-care-physician-metrics'',
    headers := jsonb_build_object(''Content-Type'', ''application/json'', ''Authorization'', ''Bearer '' || current_setting(''app.settings.service_role_key'', true)),
    body    := ''{}''::jsonb
  );
  ', 'localhost', 5432, 'postgres', 'postgres', TRUE, 'patient-care-physician-metrics');
INSERT INTO cron.job ("jobid", "schedule", "command", "nodename", "nodeport", "database", "username", "active", "jobname") VALUES (319, '0 4 1 * *', '
  SELECT net.http_post(
    url     := ''https://bbqgvoxvrojhcykbrvcn.supabase.co/functions/v1/report-hospital-patient-intake'',
    headers := jsonb_build_object(''Content-Type'', ''application/json'', ''Authorization'', ''Bearer '' || current_setting(''app.settings.service_role_key'', true)),
    body    := ''{}''::jsonb
  );
  ', 'localhost', 5432, 'postgres', 'postgres', TRUE, 'hospital-patient-intake');
INSERT INTO cron.job ("jobid", "schedule", "command", "nodename", "nodeport", "database", "username", "active", "jobname") VALUES (320, '0 4 1 * *', '
  SELECT net.http_post(
    url     := ''https://bbqgvoxvrojhcykbrvcn.supabase.co/functions/v1/report-insurance-eligibility'',
    headers := jsonb_build_object(''Content-Type'', ''application/json'', ''Authorization'', ''Bearer '' || current_setting(''app.settings.service_role_key'', true)),
    body    := ''{}''::jsonb
  );
  ', 'localhost', 5432, 'postgres', 'postgres', TRUE, 'insurance-eligibility-report');
INSERT INTO cron.job ("jobid", "schedule", "command", "nodename", "nodeport", "database", "username", "active", "jobname") VALUES (321, '15 5 * * *', '
  SELECT net.http_post(
    url := ''https://bbqgvoxvrojhcykbrvcn.supabase.co/functions/v1/report-daily-vitals'',
    headers := jsonb_build_object(
      ''Content-Type'', ''application/json'',
      ''Authorization'', ''Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJicWd2b3h2cm9qaGN5a2JydmNuIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njg4NDQ4OTEsImV4cCI6MjA4NDQyMDg5MX0.SV4Ki7OU3Z-7jyqOQ51cAGxBLQU77u43vovrALqcASU''
    ),
    body := ''{}''
  );
  ', 'localhost', 5432, 'postgres', 'postgres', TRUE, 'daily-vitals-summary');
INSERT INTO cron.job ("jobid", "schedule", "command", "nodename", "nodeport", "database", "username", "active", "jobname") VALUES (286, '10 5 * * *', '
  SELECT net.http_post(
    url := ''https://bbqgvoxvrojhcykbrvcn.supabase.co/functions/v1/chatbot-session-summary'',
    headers := jsonb_build_object(
      ''Content-Type'', ''application/json'',
      ''Authorization'', ''Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJicWd2b3h2cm9qaGN5a2JydmNuIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njg4NDQ4OTEsImV4cCI6MjA4NDQyMDg5MX0.SV4Ki7OU3Z-7jyqOQ51cAGxBLQU77u43vovrALqcASU''
    ),
    body := ''{}''
  );
  ', 'localhost', 5432, 'postgres', 'postgres', TRUE, 'daily-chatbot-session-summary');