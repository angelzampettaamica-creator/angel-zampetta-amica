-- Angel Test Ripristino only. Requests do not themselves erase data.
CREATE TABLE private.richieste_chiusura_account (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  utente_id uuid NOT NULL UNIQUE,
  ricevuta_il timestamptz NOT NULL DEFAULT now()
);
ALTER TABLE private.richieste_chiusura_account ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON private.richieste_chiusura_account FROM PUBLIC, anon, authenticated;

CREATE FUNCTION public.richiedi_chiusura_account()
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $body$
DECLARE account_id uuid := auth.uid();
DECLARE reference_id uuid;
BEGIN
  IF account_id IS NULL OR NOT EXISTS (SELECT 1 FROM auth.users WHERE id=account_id) THEN
    RAISE insufficient_privilege USING MESSAGE='Accesso richiesto';
  END IF;
  IF public.angel_erasure_blocked() THEN
    RAISE insufficient_privilege USING MESSAGE='Account in chiusura';
  END IF;
  INSERT INTO private.richieste_chiusura_account AS r(utente_id) VALUES(account_id)
    ON CONFLICT (utente_id) DO UPDATE SET utente_id=excluded.utente_id
    RETURNING r.id INTO reference_id;
  RETURN reference_id;
END;
$body$;
REVOKE ALL ON FUNCTION public.richiedi_chiusura_account() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.richiedi_chiusura_account() TO authenticated;
NOTIFY pgrst, 'reload schema';
