-- =============================================================================
-- Seed data: public.medical_diagnoses
-- =============================================================================

INSERT INTO public.medical_diagnoses ("diagnosis_id", "diagnosis_name", "severity", "recommendation_text") VALUES (1, 'Acute Coronary Syndrome (ACS)', 'critical', 'EMERGENCY: Call ambulance immediately. Do not move. Chew aspirin if available.');
INSERT INTO public.medical_diagnoses ("diagnosis_id", "diagnosis_name", "severity", "recommendation_text") VALUES (2, 'Stable Angina', 'high', 'Seek medical consultation within 24 hours. Avoid physical exertion.');
INSERT INTO public.medical_diagnoses ("diagnosis_id", "diagnosis_name", "severity", "recommendation_text") VALUES (3, 'Arrhythmia', 'medium', 'Schedule a cardiology appointment. Avoid caffeine and stimulants.');
INSERT INTO public.medical_diagnoses ("diagnosis_id", "diagnosis_name", "severity", "recommendation_text") VALUES (4, 'Heart Failure Exacerbation', 'high', 'Seek urgent medical attention. Elevate legs. Reduce salt intake.');
INSERT INTO public.medical_diagnoses ("diagnosis_id", "diagnosis_name", "severity", "recommendation_text") VALUES (5, 'No Acute Event Detected', 'low', 'No immediate danger. Maintain healthy lifestyle and regular check-ups.');