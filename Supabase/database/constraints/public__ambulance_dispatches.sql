-- =============================================================================
-- Constraints for: public.ambulance_dispatches
-- =============================================================================

ALTER TABLE public.ambulance_dispatches
    ADD CONSTRAINT ambulance_dispatches_phase_check CHECK (phase = ANY (ARRAY['dispatched'::text, 'en_route_to_patient'::text, 'arrived_at_patient'::text, 'transporting'::text, 'arrived_at_hospital'::text, 'completed'::text]));

ALTER TABLE public.ambulance_dispatches
    ADD CONSTRAINT ambulance_dispatches_visit_id_fkey FOREIGN KEY (visit_id) REFERENCES hospital_visits(visit_id);

ALTER TABLE public.ambulance_dispatches
    ADD CONSTRAINT ambulance_dispatches_pkey PRIMARY KEY (dispatch_id);

ALTER TABLE public.ambulance_dispatches
    ADD CONSTRAINT ambulance_dispatches_tracking_token_key UNIQUE (tracking_token);