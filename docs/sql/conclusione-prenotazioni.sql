-- Estende il ciclo prenotazioni senza aggiornare le righe storiche.
alter table public.prenotazioni drop constraint prenotazioni_stato_check,
 add constraint prenotazioni_stato_check check (stato in ('in_attesa','accettata','rifiutata','annullata','completata'));
-- Mantiene il blocco sovrapposizioni anche dopo la conclusione.
alter table public.prenotazioni drop constraint prenotazioni_custode_no_overlap,
 add constraint prenotazioni_custode_no_overlap exclude using gist
 (custode_id with =, daterange(data_inizio,data_fine,'[]') with &&)
 where (stato in ('accettata','completata'));

create or replace function public.gestisci_stato_prenotazione()
returns trigger language plpgsql set search_path to '' as $$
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
 if old.stato <> 'in_attesa' then raise exception 'Prenotazione già gestita'; end if;
 if auth.uid()=old.custode_id and new.stato in ('accettata','rifiutata') then
  return new;
 end if;
 if auth.uid()=old.proprietario_id and new.stato='annullata' then return new; end if;
 raise exception 'Operazione non consentita';
end;
$$;

alter policy recensione_verificata on public.recensioni
 with check (proprietario_id=(select auth.uid()) and exists (
 select 1 from public.prenotazioni p
 where p.id=recensioni.prenotazione_id and p.proprietario_id=recensioni.proprietario_id
 and p.custode_id=recensioni.custode_id and p.stato='completata'
 and p.data_fine<(now() at time zone 'Europe/Rome')::date));

create or replace function public.notifica_risposta_prenotazione()
returns trigger language plpgsql security definer set search_path to '' as $$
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
   values(new.custode_id,'prenotazione_annullata','Il proprietario ha annullato la richiesta di custodia.',false);
  elsif new.stato='completata' then
   insert into public.notifiche(utente_id,tipo,messaggio,letta)
   values(new.custode_id,'prenotazione_completata','Il proprietario ha confermato la conclusione della custodia.',false);
  end if;
 end if;
 return new;
end;
$$;
