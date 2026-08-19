-- =============================================================================
-- Constraints for: public.visit_status_history
-- =============================================================================

ALTER TABLE public.visit_status_history
    ADD CONSTRAINT visit_status_history_changed_by_role_check CHECK (changed_by_role = ANY (ARRAY['system'::text, 'doctor'::text, 'hospital'::text]));

ALTER TABLE public.visit_status_history
    ADD CONSTRAINT visit_status_history_visit_id_fkey FOREIGN KEY (visit_id) REFERENCES hospital_visits(visit_id);

ALTER TABLE public.visit_status_history
    ADD CONSTRAINT visit_status_history_pkey PRIMARY KEY (id);