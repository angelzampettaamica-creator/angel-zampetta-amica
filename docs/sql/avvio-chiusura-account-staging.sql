CREATE FUNCTION private.avvia_chiusura_account(p_account uuid, p_scadenza timestamptz)
RETURNS bigint LANGUAGE plpgsql SET search_path = '' AS $body$
BEGIN
  PERFORM 1 FROM auth.users WHERE id = p_account FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Account non disponibile'; END IF;
  IF p_scadenza IS NULL OR p_scadenza <= now() THEN
    RAISE EXCEPTION 'Scadenza non valida';
  END IF;
  INSERT INTO private.account_erasure_blocks(user_id)
  VALUES (p_account) ON CONFLICT (user_id) DO NOTHING;
  RETURN private.salva_storico_custodie_minimo(p_account,p_scadenza);
END;
$body$;
REVOKE ALL ON FUNCTION private.avvia_chiusura_account(uuid,timestamptz) FROM PUBLIC, anon, authenticated;
