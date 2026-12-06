-- Angel Test Ripristino only. Operator-only; requires prior cleanup via Storage API.
CREATE FUNCTION private.finalizza_chiusura_account(p_account uuid)
RETURNS boolean LANGUAGE plpgsql SET search_path = '' AS $body$
BEGIN
  IF p_account IS NULL THEN RAISE EXCEPTION 'Account obbligatorio'; END IF;
  PERFORM 1 FROM auth.users WHERE id=p_account FOR UPDATE;
  IF NOT FOUND THEN
    IF EXISTS (SELECT 1 FROM private.account_erasure_blocks WHERE user_id=p_account) THEN RETURN false; END IF;
    RAISE EXCEPTION 'Account non disponibile';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM private.account_erasure_blocks WHERE user_id=p_account) THEN
    RAISE EXCEPTION 'Avvio chiusura obbligatorio';
  END IF;
  IF EXISTS (SELECT 1 FROM storage.objects WHERE owner_id=p_account::text OR split_part(name,'/',1)=p_account::text) THEN
    RAISE EXCEPTION 'Rimuovere prima i file mediante Storage API';
  END IF;
  IF EXISTS (SELECT 1 FROM public.prenotazioni WHERE p_account IN (proprietario_id,custode_id))
     OR EXISTS (SELECT 1 FROM public.messaggi WHERE p_account IN (mittente_id,destinatario_id))
     OR EXISTS (SELECT 1 FROM public.recensioni WHERE p_account IN (proprietario_id,custode_id))
     OR EXISTS (SELECT 1 FROM public.richieste_assistenza WHERE utente_id=p_account)
     OR EXISTS (SELECT 1 FROM public.segnalazioni WHERE p_account IN (autore_id,segnalato_id))
     OR EXISTS (SELECT 1 FROM public.annunci_solidali WHERE autore_id=p_account)
     OR EXISTS (SELECT 1 FROM public.commenti_solidali WHERE autore_id=p_account)
     OR EXISTS (SELECT 1 FROM public.segnalazioni_solidali WHERE p_account IN (segnalante_id,revisore_id))
     OR EXISTS (SELECT 1 FROM public.amministratori WHERE utente_id=p_account)
     OR EXISTS (SELECT 1 FROM public.moderatori WHERE utente_id=p_account)
     OR EXISTS (SELECT 1 FROM public.eventi_prenotazione WHERE autore_id=p_account)
     OR EXISTS (SELECT 1 FROM public.registro_moderazione WHERE attore=p_account)
     OR EXISTS (SELECT 1 FROM public.registro_ruoli WHERE p_account IN (attore,destinatario))
     OR EXISTS (SELECT 1 FROM private.registro_sospensioni WHERE p_account IN (utente_id,attore))
     OR EXISTS (SELECT 1 FROM private.sospensioni_account WHERE utente_id=p_account)
     OR EXISTS (SELECT 1 FROM private.storico_interventi WHERE p_account IN (attore,elemento_id)) THEN
    RAISE EXCEPTION 'Dati condivisi o vincoli da verificare prima della cancellazione';
  END IF;
  DELETE FROM public.prenotazioni_nascoste WHERE utente_id=p_account;
  DELETE FROM public.indisponibilita_custodi WHERE custode_id=p_account;
  DELETE FROM public.notifiche WHERE utente_id=p_account;
  DELETE FROM public.avatar_utenti WHERE utente_id=p_account;
  DELETE FROM public.nomi_chat WHERE utente_id=p_account;
  DELETE FROM public.animali WHERE proprietario_id=p_account;
  DELETE FROM public.profili_custodi WHERE id=p_account;
  DELETE FROM public.profili WHERE id=p_account;
  DELETE FROM private.limiti_attivita WHERE utente_id=p_account;
  DELETE FROM auth.users WHERE id=p_account;
  -- Retained separately for replay and rejection of already-issued access tokens.
  RETURN true;
END;
$body$;
REVOKE ALL ON FUNCTION private.finalizza_chiusura_account(uuid) FROM PUBLIC, anon, authenticated, service_role;
