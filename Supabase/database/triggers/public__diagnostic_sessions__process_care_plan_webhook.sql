-- =============================================================================
-- Trigger: process_care_plan_webhook on public.diagnostic_sessions
-- =============================================================================

CREATE TRIGGER process_care_plan_webhook AFTER UPDATE ON diagnostic_sessions FOR EACH ROW EXECUTE FUNCTION supabase_functions.http_request('https://bbqgvoxvrojhcykbrvcn.supabase.co/functions/v1/process-care-plan', 'POST', '{"Content-type":"application/json","Authorization":"Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJicWd2b3h2cm9qaGN5a2JydmNuIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc2ODg0NDg5MSwiZXhwIjoyMDg0NDIwODkxfQ.rRHkSND8aHsAApOTTAhoeJa3UZHZRbLIBszk9bF5KI0"}', '{}', '5000');