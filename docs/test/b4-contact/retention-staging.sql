CREATE EXTENSION IF NOT EXISTS pg_cron;
CREATE FUNCTION b4_contact.purge_expired_tickets()
RETURNS integer LANGUAGE plpgsql SECURITY INVOKER SET search_path=''
AS $$ DECLARE affected integer; BEGIN
 DELETE FROM b4_contact.tickets
 WHERE resolved_at IS NOT NULL AND resolved_at <= now() - interval '90 days';
 GET DIAGNOSTICS affected = ROW_COUNT;
 DELETE FROM b4_contact.limits WHERE expires_at <= now();
 RETURN affected;
END $$;
REVOKE ALL ON FUNCTION b4_contact.purge_expired_tickets() FROM PUBLIC, anon, authenticated, service_role;
SELECT cron.schedule('b4-contact-retention-staging','15 2 * * *','select b4_contact.purge_expired_tickets();');
