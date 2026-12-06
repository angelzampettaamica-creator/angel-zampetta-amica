-- Angel Test Ripristino only. Operator-only. Closed, undisputed test bookings.
CREATE FUNCTION private.risolvi_custodia_per_chiusura(p_account uuid,p_prenotazione uuid)
RETURNS boolean LANGUAGE plpgsql SET search_path = '' AS $body$
DECLARE p public.prenotazioni%ROWTYPE;
DECLARE controparte uuid;
BEGIN
  IF p_account IS NULL OR p_prenotazione IS NULL OR NOT EXISTS (
    SELECT 1 FROM private.account_erasure_blocks WHERE user_id=p_account
  ) THEN RAISE EXCEPTION 'Avvio chiusura obbligatorio'; END IF;
  SELECT * INTO p FROM public.prenotazioni WHERE id=p_prenotazione FOR UPDATE;
  IF NOT FOUND THEN RETURN false; END IF;
  IF p_account IS DISTINCT FROM p.proprietario_id AND p_account IS DISTINCT FROM p.custode_id THEN
    RAISE EXCEPTION 'Prenotazione estranea alla richiesta';
  END IF;
  IF p.stato IS DISTINCT FROM 'completata' OR p.data_fine >= (now() AT TIME ZONE 'Europe/Rome')::date
    OR EXISTS (SELECT 1 FROM public.richieste_assistenza WHERE prenotazione_id=p.id)
    OR EXISTS (SELECT 1 FROM public.recensioni WHERE prenotazione_id=p.id)
    OR EXISTS (SELECT 1 FROM public.segnalazioni WHERE p_account IN (autore_id,segnalato_id))
    OR EXISTS (SELECT 1 FROM public.eventi_prenotazione WHERE prenotazione_id=p.id
               AND autore_id IS NOT NULL AND autore_id NOT IN (p.proprietario_id,p.custode_id))
  THEN RAISE EXCEPTION 'Dipendenza condivisa da esaminare'; END IF;
  controparte := CASE WHEN p_account=p.proprietario_id THEN p.custode_id ELSE p.proprietario_id END;
  IF NOT EXISTS (SELECT 1 FROM private.storico_custodie_minimo
    WHERE prenotazione_id=p.id AND controparte_id=controparte AND stato=p.stato AND scadenza>now())
  THEN RAISE EXCEPTION 'Storico minimo da predisporre'; END IF;
  DELETE FROM public.eventi_prenotazione WHERE prenotazione_id=p.id;
  DELETE FROM public.prenotazioni WHERE id=p.id;
  RETURN true;
END;
$body$;
REVOKE ALL ON FUNCTION private.risolvi_custodia_per_chiusura(uuid,uuid) FROM PUBLIC, anon, authenticated, service_role;
