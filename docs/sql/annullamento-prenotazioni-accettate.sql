-- Annullamento prima del giorno iniziale, da entrambe le parti.
CREATE OR REPLACE FUNCTION public.gestisci_stato_prenotazione()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
begin
 if new.id is distinct from old.id
 or new.proprietario_id is distinct from old.proprietario_id
 or new.custode_id is distinct from old.custode_id
 or new.animale_id is distinct from old.animale_id
 or new.data_inizio is distinct from old.data_inizio
 or new.data_fine is distinct from old.data_fine
 or new.servizio is distinct from old.servizio
 or new.note is distinct from old.note
 or new.created_at is distinct from old.created_at then
  raise exception 'Non puoi modificare i dati della prenotazione';
 end if;
 if old.stato='accettata' and new.stato='completata' then
  if auth.uid() is distinct from old.proprietario_id then
   raise exception 'Solo il proprietario può confermare la conclusione';
  end if;
  if old.data_fine >= (now() at time zone 'Europe/Rome')::date then
   raise exception 'Il periodo della custodia non è ancora terminato';
  end if;
  return new;
 end if;
 if old.stato='accettata' and new.stato='annullata' then
  if auth.uid() is distinct from old.proprietario_id and auth.uid() is distinct from old.custode_id then
   raise exception 'Operazione non consentita';
  end if;
  if old.data_inizio <= (clock_timestamp() at time zone 'Europe/Rome')::date then
   raise exception 'Custodia prevista da oggi o già iniziata: contatta l’assistenza';
  end if;
  return new;
 end if;
 if old.stato <> 'in_attesa' then raise exception 'Prenotazione già gestita'; end if;
 if auth.uid()=old.custode_id and new.stato in ('accettata','rifiutata') then
  return new;
 end if;
 if auth.uid()=old.proprietario_id and new.stato='annullata' then return new; end if;
 raise exception 'Operazione non consentita';
end;
$function$;

CREATE OR REPLACE FUNCTION public.notifica_risposta_prenotazione()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
 if new.stato is distinct from old.stato then
  if new.stato='accettata' then
   insert into public.notifiche(utente_id,tipo,messaggio,letta)
   values(new.proprietario_id,'prenotazione_accettata','Il custode ha accettato la tua prenotazione.',false);
  elsif new.stato='rifiutata' then
   insert into public.notifiche(utente_id,tipo,messaggio,letta)
   values(new.proprietario_id,'prenotazione_rifiutata','Il custode ha rifiutato la tua prenotazione.',false);
  elsif new.stato='annullata' then
   insert into public.notifiche(utente_id,tipo,messaggio,letta)
   values(case when auth.uid()=new.custode_id then new.proprietario_id else new.custode_id end,
    'prenotazione_annullata',
    case when old.stato='accettata' then
     case when auth.uid()=new.custode_id then 'Il custode ha annullato la prenotazione confermata.' else 'Il proprietario ha annullato la prenotazione confermata.' end
    else 'Il proprietario ha annullato la richiesta di custodia.' end
    || ' Periodo: '||to_char(new.data_inizio,'DD/MM/YYYY')||' – '||to_char(new.data_fine,'DD/MM/YYYY')||'.',false);
  elsif new.stato='completata' then
   insert into public.notifiche(utente_id,tipo,messaggio,letta)
   values(new.custode_id,'prenotazione_completata','Il proprietario ha confermato la conclusione della custodia.',false);
  end if;
 end if;
 return new;
end;
$function$;
