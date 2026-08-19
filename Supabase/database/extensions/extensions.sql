-- =============================================================================
-- PostgreSQL Extensions
-- =============================================================================

-- Extension: http
CREATE EXTENSION IF NOT EXISTS http
    WITH SCHEMA extensions;

COMMENT ON EXTENSION http IS $$HTTP client for PostgreSQL, allows web page retrieval inside the database.$$;

-- Extension: pg_cron
CREATE EXTENSION IF NOT EXISTS pg_cron
    WITH SCHEMA pg_catalog;

COMMENT ON EXTENSION pg_cron IS $$Job scheduler for PostgreSQL$$;

-- Extension: pg_net
CREATE EXTENSION IF NOT EXISTS pg_net;

COMMENT ON EXTENSION pg_net IS $$Async HTTP$$;

-- Extension: pg_stat_statements
CREATE EXTENSION IF NOT EXISTS pg_stat_statements
    WITH SCHEMA extensions;

COMMENT ON EXTENSION pg_stat_statements IS $$track planning and execution statistics of all SQL statements executed$$;

-- Extension: pgcrypto
CREATE EXTENSION IF NOT EXISTS pgcrypto
    WITH SCHEMA extensions;

COMMENT ON EXTENSION pgcrypto IS $$cryptographic functions$$;

-- Extension: supabase_vault
CREATE EXTENSION IF NOT EXISTS supabase_vault
    WITH SCHEMA vault;

COMMENT ON EXTENSION supabase_vault IS $$Supabase Vault Extension$$;

-- Extension: uuid-ossp
CREATE EXTENSION IF NOT EXISTS uuid-ossp
    WITH SCHEMA extensions;

COMMENT ON EXTENSION uuid-ossp IS $$generate universally unique identifiers (UUIDs)$$;
