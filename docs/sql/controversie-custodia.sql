alter table public.richieste_assistenza add column prenotazione_id uuid references public.prenotazioni(id),
 add column tipo_problema text check (tipo_problema in ('controversia','non_svolta','urgenza')),
 add constraint assistenza_collegamento_check check ((prenotazione_id is null and tipo_problema is null) or (prenotazione_id is not null and tipo_problema is not null and categoria='prenotazioni'));
grant insert(prenotazione_id,tipo_problema) on public.richieste_assistenza to authenticated;
create index assistenza_prenotazione_idx on public.richieste_assistenza(prenotazione_id) where prenotazione_id is not null;

create function private.verifica_assistenza_prenotazione() returns trigger
language plpgsql security definer set search_path to '' as $$
declare p public.prenotazioni%rowtype;
begin
 if new.prenotazione_id is null then return new; end if;
 select * into p from public.prenotazioni where id=new.prenotazione_id for update;
 if not found or auth.uid() is null or new.utente_id is distinct from auth.uid() or (auth.uid() is distinct from p.proprietario_id and auth.uid() is distinct from p.custode_id) then raise exception 'Prenotazione non disponibile' using errcode='42501'; end if;
 if p.stato not in ('accettata','completata') then raise exception 'Prenotazione non idonea alla richiesta collegata'; end if;
 return new;
end; $$;
revoke all on function private.verifica_assistenza_prenotazione() from public,anon,authenticated;
create trigger verifica_assistenza_prenotazione before insert on public.richieste_assistenza for each row execute function private.verifica_assistenza_prenotazione();

create function private.blocca_conclusione_contestata() returns trigger
language plpgsql security definer set search_path to '' as $$
begin
 if new.stato='completata' and old.stato='accettata' and exists(select 1 from public.richieste_assistenza a where a.prenotazione_id=old.id and a.stato<>'chiusa') then
 raise exception 'Esiste una richiesta di assistenza aperta per questa custodia';
 end if;
 return new;
end; $$;
revoke all on function private.blocca_conclusione_contestata() from public,anon,authenticated;
create trigger blocca_conclusione_contestata before update of stato on public.prenotazioni for each row execute function private.blocca_conclusione_contestata();

alter table public.prenotazioni drop constraint prenotazioni_stato_check,
 add constraint prenotazioni_stato_check check (stato in ('in_attesa','accettata','rifiutata','annullata','completata','non_svolta'));

create or replace function public.gestisci_stato_prenotazione()
returns trigger language plpgsql set search_path to '' as $$
begin
 if new.id is distinct from old.id or new.proprietario_id is distinct from old.proprietario_id or new.custode_id is distinct from old.custode_id or new.animale_id is distinct from old.animale_id or new.data_inizio is distinct from old.data_inizio or new.data_fine is distinct from old.data_fine or new.servizio is distinct from old.servizio or new.note is distinct from old.note or new.created_at is distinct from old.created_at then raise exception 'Non puoi modificare i dati della prenotazione'; end if;
 if old.stato='accettata' and new.stato='non_svolta' then
  if auth.uid() is null or auth.uid() in (old.proprietario_id,old.custode_id) or not exists(select 1 from public.amministratori a where a.utente_id=auth.uid() and a.ruolo='fondatore') then raise exception 'Operazione non consentita'; end if;
  if old.data_fine >= (clock_timestamp() at time zone 'Europe/Rome')::date then raise exception 'Il periodo della custodia non è ancora terminato'; end if;
  if not exists(select 1 from public.richieste_assistenza a where a.prenotazione_id=old.id and a.stato<>'chiusa') then raise exception 'Richiesta di assistenza aperta necessaria'; end if;
  if exists(select 1 from public.recensioni r where r.prenotazione_id=old.id) then raise exception 'Recensione già presente: necessaria revisione manuale'; end if;
  return new;
 end if;
 if old.stato='accettata' and new.stato='completata' then
  if auth.uid() is distinct from old.proprietario_id then raise exception 'Solo il proprietario può confermare la conclusione'; end if;
  if old.data_fine >= (now() at time zone 'Europe/Rome')::date then raise exception 'Il periodo della custodia non è ancora terminato'; end if;
  return new;
 end if;
 if old.stato='accettata' and new.stato='annullata' then
  if auth.uid() is distinct from old.proprietario_id and auth.uid() is distinct from old.custode_id then raise exception 'Operazione non consentita'; end if;
  if old.data_inizio <= (clock_timestamp() at time zone 'Europe/Rome')::date then raise exception 'Custodia prevista da oggi o già iniziata: contatta l’assistenza'; end if;
  return new;
 end if;
 if old.stato <> 'in_attesa' then raise exception 'Prenotazione già gestita'; end if;
 if auth.uid()=old.custode_id and new.stato in ('accettata','rifiutata') then return new; end if;
 if auth.uid()=old.proprietario_id and new.stato='annullata' then return new; end if;
 raise exception 'Operazione non consentita';
end; $$;

create function public.risolvi_custodia_non_svolta(p_richiesta uuid,p_motivo text) returns void
language plpgsql security definer set search_path to '' as $$
declare a public.richieste_assistenza%rowtype; p public.prenotazioni%rowtype;
begin
 if not exists(select 1 from public.amministratori where utente_id=auth.uid() and ruolo='fondatore') then raise exception 'Accesso negato' using errcode='42501'; end if;
 if char_length(btrim(coalesce(p_motivo,''))) not between 10 and 2500 then raise exception 'Motivazione obbligatoria (10–2500 caratteri)'; end if;
 select * into a from public.richieste_assistenza where id=p_richiesta;
 if not found or a.prenotazione_id is null or a.stato='chiusa' then raise exception 'Richiesta collegata aperta necessaria'; end if;
 select * into p from public.prenotazioni where id=a.prenotazione_id for update;
 select * into a from public.richieste_assistenza where id=p_richiesta for update;
 if not found or a.stato='chiusa' or a.prenotazione_id is distinct from p.id or a.utente_id not in (p.proprietario_id,p.custode_id) or p.stato<>'accettata' then raise exception 'Richiesta o prenotazione non disponibile'; end if;
 if auth.uid() in (p.proprietario_id,p.custode_id) then raise exception 'Il fondatore non può decidere una propria controversia'; end if;
 update public.prenotazioni set stato='non_svolta' where id=p.id;
 update public.richieste_assistenza set stato='chiusa',risposta='Custodia classificata come non svolta. Motivazione: '||btrim(p_motivo) where id=a.id;
 insert into public.notifiche(utente_id,tipo,messaggio,letta)
 values(p.proprietario_id,'prenotazione_non_svolta','L’assistenza ha classificato la custodia come non svolta. Consulta lo storico. Periodo: '||to_char(p.data_inizio,'DD/MM/YYYY')||' – '||to_char(p.data_fine,'DD/MM/YYYY'),false),
 (p.custode_id,'prenotazione_non_svolta','L’assistenza ha classificato la custodia come non svolta. Consulta lo storico. Periodo: '||to_char(p.data_inizio,'DD/MM/YYYY')||' – '||to_char(p.data_fine,'DD/MM/YYYY'),false);
end; $$;
revoke all on function public.risolvi_custodia_non_svolta(uuid,text) from public,anon,authenticated;
grant execute on function public.risolvi_custodia_non_svolta(uuid,text) to authenticated;
