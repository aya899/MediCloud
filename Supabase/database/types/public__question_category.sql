-- =============================================================================
-- Type: public.question_category
-- =============================================================================

CREATE TYPE public.question_category AS ENUM (
    'emergency_red_flags', 'chest_pain', 'heart_rhythm', 'heart_failure'
);