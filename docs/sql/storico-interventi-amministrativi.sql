-- I collaboratori moderano contenuti altrui tramite oscuramento, non cancellazione.
alter policy commenti_elimina on public.commenti_solidali using (autore_id=(select auth.uid()));

create table private.storico_interventi (
 id bigint generated always as identity primary key,
 attore uuid not null,
 ruolo text not null,
 area text not null,
 elemento_id uuid not null,
 prima text not null,
 dopo text not null,
 avvenuto_il timestamptz not null default clock_timestamp()
);
alter table private.storico_interventi enable row level security;
revoke all on private.storico_interventi from public,anon,authenticated;

create function private.registra_intervento_admin() returns trigger
language plpgsql security definer set search_path to '' as $$
declare r text; prima text; dopo text;
begin
 select ruolo into r from public.amministratori where utente_id=auth.uid();
 if r is null then return new; end if;
 case tg_table_name
 when 'annunci_solidali' then prima=old.stato; dopo=new.stato;
 when 'commenti_solidali' then prima=old.nascosto::text; dopo=new.nascosto::text;
 when 'segnalazioni_solidali' then prima=old.esito; dopo=new.esito;
 when 'segnalazioni' then prima=old.stato; dopo=new.stato;
 when 'richieste_assistenza' then prima=old.stato; dopo=new.stato;
 else return new;
 end case;
 if prima is distinct from dopo then
 insert into private.storico_interventi(attore,ruolo,area,elemento_id,prima,dopo)
 values(auth.uid(),r,tg_table_name,new.id,prima,dopo);
 end if;
 return new;
end; $$;
revoke all on function private.registra_intervento_admin() from public,anon,authenticated;
create trigger storico_admin_annunci after update of stato on public.annunci_solidali for each row execute function private.registra_intervento_admin();
create trigger storico_admin_commenti after update of nascosto on public.commenti_solidali for each row execute function private.registra_intervento_admin();
create trigger storico_admin_segnalazioni after update of esito on public.segnalazioni_solidali for each row execute function private.registra_intervento_admin();
create trigger storico_admin_profili after update of stato on public.segnalazioni for each row execute function private.registra_intervento_admin();
create trigger storico_admin_assistenza after update of stato on public.richieste_assistenza for each row execute function private.registra_intervento_admin();

create function public.storico_interventi_admin(p_prima_di bigint default null)
returns table(id bigint,attore uuid,ruolo text,area text,elemento_id uuid,prima text,dopo text,avvenuto_il timestamptz)
language plpgsql stable security definer set search_path to '' as $$
begin
 if not exists(select 1 from public.amministratori a where a.utente_id=auth.uid() and a.ruolo='fondatore') then raise exception 'Accesso negato' using errcode='42501'; end if;
 return query select s.id,s.attore,s.ruolo,s.area,s.elemento_id,s.prima,s.dopo,s.avvenuto_il
 from private.storico_interventi s where p_prima_di is null or s.id<p_prima_di order by s.id desc limit 30;
end; $$;
revoke all on function public.storico_interventi_admin(bigint) from public,anon,authenticated;
grant execute on function public.storico_interventi_admin(bigint) to authenticated;
