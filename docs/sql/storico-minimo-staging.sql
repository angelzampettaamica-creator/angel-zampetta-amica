CREATE TABLE private.storico_custodie_minimo (
  prenotazione_id uuid NOT NULL,
  controparte_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  stato text NOT NULL CHECK (stato IN ('completata','rifiutata','annullata','non_svolta')),
  scadenza timestamptz NOT NULL,
  PRIMARY KEY (prenotazione_id, controparte_id)
);
ALTER TABLE private.storico_custodie_minimo ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON private.storico_custodie_minimo FROM PUBLIC, anon, authenticated;

CREATE FUNCTION private.salva_storico_custodie_minimo(p_account uuid, p_scadenza timestamptz)
RETURNS bigint LANGUAGE plpgsql SET search_path = '' AS $body$
DECLARE n bigint;
BEGIN
  IF p_scadenza IS NULL OR p_scadenza <= now() OR NOT EXISTS (
    SELECT 1 FROM private.account_erasure_blocks WHERE user_id = p_account
  ) THEN RAISE EXCEPTION 'Account non bloccato o scadenza non valida'; END IF;
  IF EXISTS (
    SELECT 1 FROM public.prenotazioni
    WHERE p_account IN (proprietario_id,custode_id) AND stato IN ('in_attesa','accettata')
  ) THEN RAISE EXCEPTION 'Prenotazione attiva da gestire'; END IF;

  INSERT INTO private.storico_custodie_minimo (prenotazione_id,controparte_id,stato,scadenza)
  SELECT id, CASE WHEN p_account=proprietario_id THEN custode_id ELSE proprietario_id END, stato, p_scadenza
  FROM public.prenotazioni
  WHERE p_account IN (proprietario_id,custode_id)
  ON CONFLICT (prenotazione_id,controparte_id) DO NOTHING;
  GET DIAGNOSTICS n = ROW_COUNT;
  RETURN n;
END;
$body$;
REVOKE ALL ON FUNCTION private.salva_storico_custodie_minimo(uuid,timestamptz) FROM PUBLIC, anon, authenticated;

CREATE FUNCTION public.storico_custodie_minimo()
RETURNS TABLE(stato text) LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $body$
  SELECT s.stato FROM private.storico_custodie_minimo s
  WHERE s.controparte_id=auth.uid() AND s.scadenza>now() AND NOT public.angel_erasure_blocked()
$body$;
REVOKE ALL ON FUNCTION public.storico_custodie_minimo() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.storico_custodie_minimo() TO authenticated;
NOTIFY pgrst, 'reload schema';
