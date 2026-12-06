-- Apply only to Angel Test Ripristino.
CREATE FUNCTION private.verifica_profilo_base_completo()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $body$
DECLARE account_id uuid;
BEGIN
  IF TG_TABLE_NAME = 'prenotazioni' THEN
    account_id := NEW.proprietario_id;
  ELSE
    account_id := NEW.id;
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM public.profili
    WHERE id=account_id AND nullif(btrim(nome),'') IS NOT NULL AND nullif(btrim(comune),'') IS NOT NULL
  ) THEN
    RAISE check_violation USING MESSAGE = 'Completa il profilo personale con nome e comune nell’Area personale.';
  END IF;
  IF TG_TABLE_NAME = 'prenotazioni' THEN
    IF NOT EXISTS (
      SELECT 1 FROM public.profili
      WHERE id=NEW.custode_id AND nullif(btrim(nome),'') IS NOT NULL AND nullif(btrim(comune),'') IS NOT NULL
    ) THEN
      RAISE check_violation USING MESSAGE = 'Il custode deve completare il profilo personale prima di ricevere richieste.';
    END IF;
  END IF;
  RETURN NEW;
END;
$body$;
REVOKE ALL ON FUNCTION private.verifica_profilo_base_completo() FROM PUBLIC, anon, authenticated;

CREATE TRIGGER verifica_profilo_base_prenotazione
BEFORE INSERT ON public.prenotazioni FOR EACH ROW
EXECUTE FUNCTION private.verifica_profilo_base_completo();

CREATE TRIGGER verifica_profilo_base_custode
BEFORE INSERT OR UPDATE ON public.profili_custodi FOR EACH ROW
EXECUTE FUNCTION private.verifica_profilo_base_completo();

CREATE FUNCTION private.notifica_nuovo_messaggio()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $body$
BEGIN
  INSERT INTO public.notifiche (utente_id,tipo,messaggio,letta)
  VALUES (NEW.destinatario_id,'nuovo_messaggio','Hai ricevuto un nuovo messaggio.',false);
  RETURN NEW;
END;
$body$;
REVOKE ALL ON FUNCTION private.notifica_nuovo_messaggio() FROM PUBLIC, anon, authenticated;

CREATE TRIGGER notifica_nuovo_messaggio
AFTER INSERT ON public.messaggi FOR EACH ROW
EXECUTE FUNCTION private.notifica_nuovo_messaggio();
