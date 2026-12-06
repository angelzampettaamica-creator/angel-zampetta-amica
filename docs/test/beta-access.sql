CREATE TABLE private.beta_admission (
  user_id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  starts_at timestamptz NOT NULL,
  expires_at timestamptz NOT NULL,
  revoked_at timestamptz,
  CHECK (expires_at > starts_at)
);
REVOKE ALL ON private.beta_admission FROM PUBLIC, anon, authenticated;

CREATE FUNCTION public.angel_beta_allowed() RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = ''
AS $$
  SELECT EXISTS (
    SELECT 1 FROM private.beta_admission
    WHERE user_id = auth.uid() AND revoked_at IS NULL
      AND starts_at <= statement_timestamp() AND expires_at > statement_timestamp()
  );
$$;
REVOKE ALL ON FUNCTION public.angel_beta_allowed() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.angel_beta_allowed() TO authenticated;

CREATE FUNCTION public.angel_beta_pre_request() RETURNS void
LANGUAGE plpgsql SECURITY INVOKER SET search_path = ''
AS $$
BEGIN
  IF current_user = 'anon' THEN
    RAISE EXCEPTION 'Beta access denied' USING ERRCODE = '42501';
  END IF;
  PERFORM public.angel_erasure_pre_request();
  IF current_user = 'authenticated' AND NOT public.angel_beta_allowed() THEN
    RAISE EXCEPTION 'Beta access denied' USING ERRCODE = '42501';
  END IF;
END;
$$;
REVOKE ALL ON FUNCTION public.angel_beta_pre_request() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.angel_beta_pre_request() TO anon, authenticated, service_role;
ALTER ROLE authenticator SET pgrst.db_pre_request = 'public.angel_beta_pre_request';
NOTIFY pgrst, 'reload config';

CREATE POLICY angel_beta_storage ON storage.objects AS RESTRICTIVE
  FOR ALL TO authenticated USING ((SELECT public.angel_beta_allowed()))
  WITH CHECK ((SELECT public.angel_beta_allowed()));
CREATE POLICY angel_beta_notifiche ON public.notifiche AS RESTRICTIVE
  FOR SELECT TO authenticated USING ((SELECT public.angel_beta_allowed()));
