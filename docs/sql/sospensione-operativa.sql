-- Sospensione operativa reversibile. Non modifica Supabase Auth.
create table private.sospensioni_account (
 utente_id uuid primary key references auth.users(id) on delete cascade,
 attiva boolean not null,
 motivo text not null check (char_length(btrim(motivo)) between 1 and 1000),
 modificata_il timestamptz not null default now()
);
create table private.registro_sospensioni (
 id bigint generated always as identity primary key,
 utente_id uuid not null,
 attore uuid not null,
 attiva boolean not null,
 motivo text not null,
 creato_il timestamptz not null default now()
);
alter table private.sospensioni_account enable row level security;
alter table private.registro_sospensioni enable row level security;
revoke all on private.sospensioni_account,private.registro_sospensioni from public,anon,authenticated;

create function private.account_sospeso(p_id uuid) returns boolean
language sql stable security definer set search_path to '' as $$
 select exists(select 1 from private.sospensioni_account where utente_id=p_id and attiva);
$$;
revoke all on function private.account_sospeso(uuid) from public,anon,authenticated;
grant execute on function private.account_sospeso(uuid) to authenticated;

create function public.stato_mia_sospensione() returns boolean
language sql stable security invoker set search_path to '' as $$
 select private.account_sospeso(auth.uid());
$$;
revoke all on function public.stato_mia_sospensione() from public,anon,authenticated;
grant execute on function public.stato_mia_sospensione() to authenticated;

create function public.stato_sospensioni(p_ids uuid[])
returns table(utente_id uuid,attiva boolean,motivo text,modificata_il timestamptz)
language plpgsql stable security definer set search_path to '' as $$
begin
 if not exists(select 1 from public.amministratori a where a.utente_id=auth.uid() and a.ruolo='fondatore') then raise exception 'Accesso negato' using errcode='42501'; end if;
 if coalesce(cardinality(p_ids),0)>100 then raise exception 'Troppi account'; end if;
 return query select s.utente_id,s.attiva,s.motivo,s.modificata_il from private.sospensioni_account s where s.utente_id=any(p_ids);
end;
$$;
revoke all on function public.stato_sospensioni(uuid[]) from public,anon,authenticated;
grant execute on function public.stato_sospensioni(uuid[]) to authenticated;

create function public.gestisci_sospensione(p_id uuid,p_attiva boolean,p_motivo text)
returns void language plpgsql security definer set search_path to '' as $$
begin
 if not exists(select 1 from public.amministratori a where a.utente_id=auth.uid() and a.ruolo='fondatore') then raise exception 'Accesso negato' using errcode='42501'; end if;
 if p_id is null or p_attiva is null or char_length(btrim(coalesce(p_motivo,''))) not between 1 and 1000 then raise exception 'Motivazione obbligatoria'; end if;
 perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(p_id::text,173));
 if not exists(select 1 from auth.users u where u.id=p_id) then raise exception 'Account non disponibile'; end if;
 if p_id=auth.uid() or exists(select 1 from public.amministratori a where a.utente_id=p_id) then raise exception 'Account protetto'; end if;
 if p_attiva=private.account_sospeso(p_id) then raise exception 'Stato già impostato'; end if;
 insert into private.sospensioni_account(utente_id,attiva,motivo,modificata_il)
 values(p_id,p_attiva,btrim(p_motivo),clock_timestamp())
 on conflict(utente_id) do update set attiva=excluded.attiva,motivo=excluded.motivo,modificata_il=excluded.modificata_il;
 insert into private.registro_sospensioni(utente_id,attore,attiva,motivo) values(p_id,auth.uid(),p_attiva,btrim(p_motivo));
end;
$$;
revoke all on function public.gestisci_sospensione(uuid,boolean,text) from public,anon,authenticated;
grant execute on function public.gestisci_sospensione(uuid,boolean,text) to authenticated;

-- Impedisce di assegnare ruoli privilegiati prima della riattivazione.
create function private.verifica_collaboratore_attivo() returns trigger
language plpgsql security definer set search_path to '' as $$
begin
 perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(new.utente_id::text,173));
 if private.account_sospeso(new.utente_id) then raise exception 'Riattivare prima il collaboratore'; end if;
 return new;
end; $$;
revoke all on function private.verifica_collaboratore_attivo() from public,anon,authenticated;
create trigger verifica_collaboratore_attivo before insert or update on public.amministratori for each row execute function private.verifica_collaboratore_attivo();

create function private.verifica_sospensione_attivita() returns trigger
language plpgsql security definer set search_path to '' as $$
begin
 if tg_op='UPDATE' and tg_table_name='prenotazioni' then
  if new.stato='accettata' and old.stato is distinct from new.stato and (private.account_sospeso(auth.uid()) or private.account_sospeso(new.proprietario_id) or private.account_sospeso(new.custode_id)) then raise exception 'Account sospeso: nuova custodia non consentita' using errcode='42501'; end if;
  return new;
 end if;
 if private.account_sospeso(auth.uid()) then raise exception 'Account sospeso: contatta l’assistenza' using errcode='42501'; end if;
 if tg_table_name='prenotazioni' then
  if private.account_sospeso(new.custode_id) then raise exception 'Custode non disponibile' using errcode='42501'; end if;
 end if;
 return new;
end;
$$;
revoke all on function private.verifica_sospensione_attivita() from public,anon,authenticated;
create trigger sospensione_messaggi before insert on public.messaggi for each row execute function private.verifica_sospensione_attivita();
create trigger sospensione_commenti before insert on public.commenti_solidali for each row execute function private.verifica_sospensione_attivita();
create trigger sospensione_annunci before insert on public.annunci_solidali for each row execute function private.verifica_sospensione_attivita();
create trigger sospensione_prenotazioni before insert or update of stato on public.prenotazioni for each row execute function private.verifica_sospensione_attivita();
create trigger sospensione_animali before insert on public.animali for each row execute function private.verifica_sospensione_attivita();
create trigger sospensione_recensioni before insert on public.recensioni for each row execute function private.verifica_sospensione_attivita();
create trigger sospensione_custodi before insert or update on public.profili_custodi for each row execute function private.verifica_sospensione_attivita();

-- Esclude dalla ricerca senza cancellare il profilo.
create or replace view public.custodi_ricerca with (security_invoker=true) as
 select c.animali,c.taglie_cani,c.servizio,c.descrizione,c.comune,c.id,p.nome
 from public.profili_custodi c left join public.nomi_chat p on c.id=p.utente_id
 where not private.account_sospeso(c.id);

-- Impedisce nuovi upload e sostituzioni nei quattro bucket; rimozione e lettura rimangono invariate.
create policy sospensione_storage_insert on storage.objects as restrictive for insert to authenticated
 with check (bucket_id not in ('foto-animali','foto-custodi','avatar-utenti','foto-solidali') or not (select private.account_sospeso(auth.uid())));
create policy sospensione_storage_update on storage.objects as restrictive for update to authenticated
 using (bucket_id not in ('foto-animali','foto-custodi','avatar-utenti','foto-solidali') or not (select private.account_sospeso(auth.uid())))
 with check (bucket_id not in ('foto-animali','foto-custodi','avatar-utenti','foto-solidali') or not (select private.account_sospeso(auth.uid())));
