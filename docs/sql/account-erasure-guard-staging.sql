-- Apply only to Angel Test Ripristino.
CREATE TABLE private.account_erasure_blocks (
  user_id uuid PRIMARY KEY,
  blocked_at timestamptz NOT NULL DEFAULT now()
);
ALTER TABLE private.account_erasure_blocks ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON private.account_erasure_blocks FROM PUBLIC, anon, authenticated;

CREATE FUNCTION public.angel_erasure_blocked() RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = ''
AS $guard$
  SELECT EXISTS (SELECT 1 FROM private.account_erasure_blocks WHERE user_id = auth.uid())
$guard$;
REVOKE ALL ON FUNCTION public.angel_erasure_blocked() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.angel_erasure_blocked() TO authenticated;

CREATE POLICY angel_erasure_block ON storage.objects AS RESTRICTIVE
FOR ALL TO authenticated
USING (NOT (SELECT public.angel_erasure_blocked()))
WITH CHECK (NOT (SELECT public.angel_erasure_blocked()));

CREATE FUNCTION public.angel_erasure_pre_request() RETURNS void
LANGUAGE plpgsql SET search_path = ''
AS $guard$
BEGIN
  IF current_user = 'authenticated' AND public.angel_erasure_blocked() THEN
    RAISE insufficient_privilege USING MESSAGE = 'Account in chiusura';
  END IF;
END;
$guard$;
REVOKE ALL ON FUNCTION public.angel_erasure_pre_request() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.angel_erasure_pre_request() TO anon, authenticated, service_role;
DO $guard$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname='authenticator' AND EXISTS
    (SELECT 1 FROM unnest(rolconfig) AS cfg WHERE cfg LIKE 'pgrst.db_pre_request=%')) THEN
    RAISE EXCEPTION 'Hook PostgREST esistente da preservare';
  END IF;
END;
$guard$;
ALTER ROLE authenticator SET pgrst.db_pre_request = 'public.angel_erasure_pre_request';
NOTIFY pgrst, 'reload config';
NOTIFY pgrst, 'reload schema';
