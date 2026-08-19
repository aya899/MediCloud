-- =============================================================================
-- RLS Policies for: storage.objects
-- =============================================================================

ALTER TABLE storage.objects ENABLE ROW LEVEL SECURITY;

CREATE POLICY Allow authenticated selects
    ON storage.objects
    AS PERMISSIVE
    FOR SELECT
    TO authenticated
    USING (bucket_id = 'medical-reports'::text);

CREATE POLICY Allow authenticated uploads
    ON storage.objects
    AS PERMISSIVE
    FOR INSERT
    TO authenticated
    WITH CHECK (bucket_id = 'medical-reports'::text);

CREATE POLICY Hospitals can upload files
    ON storage.objects
    AS PERMISSIVE
    FOR INSERT
    TO PUBLIC
    WITH CHECK (bucket_id = 'lab-result-pdfs'::text AND (EXISTS ( SELECT 1
   FROM hospitals
  WHERE hospitals.auth_id = auth.uid())));

CREATE POLICY Public Upload
    ON storage.objects
    AS PERMISSIVE
    FOR INSERT
    TO PUBLIC
    WITH CHECK (bucket_id = 'system-reports'::text);

CREATE POLICY Public can read system reports
    ON storage.objects
    AS PERMISSIVE
    FOR SELECT
    TO PUBLIC
    USING (bucket_id = 'system-reports'::text);

CREATE POLICY Service role can read system reports
    ON storage.objects
    AS PERMISSIVE
    FOR SELECT
    TO service_role
    USING (bucket_id = 'system-reports'::text);

CREATE POLICY Service role can update system reports
    ON storage.objects
    AS PERMISSIVE
    FOR UPDATE
    TO service_role
    USING (bucket_id = 'system-reports'::text);

CREATE POLICY Service role can upload system reports
    ON storage.objects
    AS PERMISSIVE
    FOR INSERT
    TO service_role
    WITH CHECK (bucket_id = 'system-reports'::text);

CREATE POLICY anyone_can_view_assets
    ON storage.objects
    AS PERMISSIVE
    FOR SELECT
    TO authenticated
    USING (bucket_id = 'assets'::text);

CREATE POLICY anyone_update_assets
    ON storage.objects
    AS PERMISSIVE
    FOR UPDATE
    TO authenticated
    USING (bucket_id = 'assets'::text);

CREATE POLICY anyone_upload_assets
    ON storage.objects
    AS PERMISSIVE
    FOR INSERT
    TO authenticated
    WITH CHECK (bucket_id = 'assets'::text);

CREATE POLICY doctor_download_care_plan
    ON storage.objects
    AS PERMISSIVE
    FOR SELECT
    TO authenticated
    USING (bucket_id = 'care_plans'::text AND auth.uid()::text = (storage.foldername(name))[1]);

CREATE POLICY doctor_download_lab
    ON storage.objects
    AS PERMISSIVE
    FOR SELECT
    TO authenticated
    USING (bucket_id = 'lab-result-pdfs'::text AND ((EXISTS ( SELECT 1
   FROM patients
  WHERE patients.id::text = (storage.foldername(objects.name))[2] AND patients.assigned_doctor_id = auth.uid())) OR (EXISTS ( SELECT 1
   FROM doctor_patient_access
  WHERE doctor_patient_access.patient_id::text = (storage.foldername(objects.name))[2] AND doctor_patient_access.doctor_id = auth.uid() AND doctor_patient_access.expires_at > now()))));

CREATE POLICY doctor_upload_care_plan
    ON storage.objects
    AS PERMISSIVE
    FOR INSERT
    TO authenticated
    WITH CHECK (bucket_id = 'care_plans'::text AND auth.uid()::text = (storage.foldername(name))[1]);

CREATE POLICY doctors_update_photo
    ON storage.objects
    AS PERMISSIVE
    FOR UPDATE
    TO authenticated
    USING (bucket_id = 'assets'::text AND (storage.foldername(name))[1] = 'doctors'::text AND (EXISTS ( SELECT 1
   FROM profiles
  WHERE profiles.id = auth.uid() AND profiles.role = 'Doctor'::user_role)));

CREATE POLICY doctors_upload_photo
    ON storage.objects
    AS PERMISSIVE
    FOR INSERT
    TO authenticated
    WITH CHECK (bucket_id = 'assets'::text AND (storage.foldername(name))[1] = 'doctors'::text AND (EXISTS ( SELECT 1
   FROM profiles
  WHERE profiles.id = auth.uid() AND profiles.role = 'Doctor'::user_role)));

CREATE POLICY hospital_download_lab
    ON storage.objects
    AS PERMISSIVE
    FOR SELECT
    TO authenticated
    USING (bucket_id = 'lab-result-pdfs'::text AND ((storage.foldername(name))[1] IN ( SELECT hospitals.hospital_id
   FROM hospitals
  WHERE hospitals.auth_id = auth.uid())));

CREATE POLICY hospital_update_lab
    ON storage.objects
    AS PERMISSIVE
    FOR UPDATE
    TO authenticated
    USING (bucket_id = 'lab-result-pdfs'::text AND ((storage.foldername(name))[1] IN ( SELECT hospitals.hospital_id
   FROM hospitals
  WHERE hospitals.auth_id = auth.uid())));

CREATE POLICY hospital_upload_lab
    ON storage.objects
    AS PERMISSIVE
    FOR INSERT
    TO authenticated
    WITH CHECK (bucket_id = 'lab-result-pdfs'::text AND ((storage.foldername(name))[1] IN ( SELECT hospitals.hospital_id
   FROM hospitals
  WHERE hospitals.auth_id = auth.uid())));

CREATE POLICY hospitals_upload_lab_results
    ON storage.objects
    AS PERMISSIVE
    FOR INSERT
    TO authenticated
    WITH CHECK (bucket_id = 'lab-result-pdfs'::text AND ((storage.foldername(name))[1] IN ( SELECT hospitals.hospital_id
   FROM hospitals
  WHERE hospitals.auth_id = auth.uid())));

CREATE POLICY patient_download_care_plan
    ON storage.objects
    AS PERMISSIVE
    FOR SELECT
    TO authenticated
    USING (bucket_id = 'care_plans'::text AND auth.uid()::text = (storage.foldername(name))[2]);

CREATE POLICY patient_download_lab
    ON storage.objects
    AS PERMISSIVE
    FOR SELECT
    TO authenticated
    USING (bucket_id = 'lab-result-pdfs'::text AND auth.uid()::text = (storage.foldername(name))[2]);

CREATE POLICY patients_update_photo
    ON storage.objects
    AS PERMISSIVE
    FOR UPDATE
    TO authenticated
    USING (bucket_id = 'assets'::text AND (storage.foldername(name))[1] = 'Patient-Photos'::text AND (EXISTS ( SELECT 1
   FROM profiles
  WHERE profiles.id = auth.uid() AND profiles.role = 'Patient'::user_role)));

CREATE POLICY patients_upload_photo
    ON storage.objects
    AS PERMISSIVE
    FOR INSERT
    TO authenticated
    WITH CHECK (bucket_id = 'assets'::text AND (storage.foldername(name))[1] = 'Patient-Photos'::text AND (EXISTS ( SELECT 1
   FROM profiles
  WHERE profiles.id = auth.uid() AND profiles.role = 'Patient'::user_role)));