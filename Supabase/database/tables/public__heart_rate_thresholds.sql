-- =============================================================================
-- Table: public.heart_rate_thresholds
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.heart_rate_thresholds (
    id integer NOT NULL,
    age_group text NOT NULL,
    min_age integer NOT NULL,
    max_age integer NOT NULL,
    normal_hr_low integer NOT NULL,
    normal_hr_high integer NOT NULL,
    warning_hr_low integer NOT NULL,
    warning_hr_high integer NOT NULL,
    critical_hr_low integer NOT NULL,
    critical_hr_high integer NOT NULL,
    normal_spo2_low double precision DEFAULT 95 NOT NULL,
    warning_spo2_low double precision DEFAULT 90 NOT NULL,
    critical_spo2_low double precision DEFAULT 85 NOT NULL
);