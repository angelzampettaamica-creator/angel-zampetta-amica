-- Candidato strutturale ricostruito dal solo materiale di prova.
-- Da riprodurre in Supabase isolato dopo provisioning dei prerequisiti.
CREATE SCHEMA IF NOT EXISTS private;

--
-- PostgreSQL database dump
--



-- Dumped from database version 17.11
-- Dumped by pg_dump version 17.12

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: account_sospeso(uuid); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.account_sospeso(p_id uuid) RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
 select exists(select 1 from private.sospensioni_account where utente_id=p_id and attiva);
$$;


--
-- Name: assistenza_data_risposta(); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.assistenza_data_risposta() RETURNS trigger
    LANGUAGE plpgsql
    SET search_path TO ''
    AS $$ begin if new.risposta is distinct from old.risposta then new.risposto_il=clock_timestamp(); end if; return new; end; $$;


--
-- Name: blocca_conclusione_contestata(); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.blocca_conclusione_contestata() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
begin
 if new.stato='completata' and old.stato='accettata' and exists(select 1 from public.richieste_assistenza a where a.prenotazione_id=old.id and a.stato<>'chiusa') then
 raise exception 'Esiste una richiesta di assistenza aperta per questa custodia';
 end if;
 return new;
end; $$;


--
-- Name: controlla_frequenza(); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.controlla_frequenza() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
declare u uuid:=auth.uid(); limite integer; durata interval; n integer; t timestamptz:=clock_timestamp();
begin
 if u is null then raise exception 'Accesso richiesto'; end if;
 case tg_table_name
 when 'messaggi' then limite:=30; durata:=interval '1 minute';
 when 'commenti_solidali' then limite:=10; durata:=interval '1 minute';
 when 'annunci_solidali' then limite:=10; durata:=interval '24 hours';
 when 'richieste_assistenza' then limite:=5; durata:=interval '24 hours';
 when 'prenotazioni' then limite:=20; durata:=interval '24 hours';
 when 'segnalazioni' then limite:=20; durata:=interval '24 hours';
 when 'segnalazioni_solidali' then limite:=20; durata:=interval '24 hours';
 when 'animali' then limite:=20; durata:=interval '24 hours';
 else raise exception 'Operazione non prevista';
 end case;
 insert into private.limiti_attivita as l(utente_id,categoria,finestra,totale)
 values(u,tg_table_name,t,1)
 on conflict(utente_id,categoria) do update set
 totale=case when l.finestra+durata<=t then 1 else l.totale+1 end,
 finestra=case when l.finestra+durata<=t then t else l.finestra end
 returning totale into n;
 if n>limite then raise exception 'Limite temporaneo raggiunto. Riprova più tardi.' using errcode='P0001'; end if;
 return new;
end;
$$;


--
-- Name: convalida_comune_italiano(); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.convalida_comune_italiano() RETURNS trigger
    LANGUAGE plpgsql
    SET search_path TO ''
    AS $$
declare canonico text;
begin
 if tg_op='UPDATE' then
   if new.comune is not distinct from old.comune then return new; end if;
 end if;
 if tg_table_name='profili' and new.comune is null then return new; end if;
 if new.comune is null or length(btrim(new.comune)) not between 2 and 100 then
   raise exception 'Seleziona un comune italiano valido con la provincia.' using errcode='23514';
 end if;
 select c.nome||' ('||c.provincia||')' into canonico from private.risolvi_comune_solidale(new.comune)c;
 if canonico is null then
   raise exception 'Comune non riconosciuto o ambiguo. Indica la provincia.' using errcode='23514';
 end if;
 new.comune=canonico;
 return new;
end
$$;


--
-- Name: data_richiesta_server(); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.data_richiesta_server() RETURNS trigger
    LANGUAGE plpgsql
    SET search_path TO ''
    AS $$ begin new.created_at=clock_timestamp(); return new; end; $$;


--
-- Name: notifica_assistenza(); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.notifica_assistenza() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$ begin if auth.uid() is null then return new; end if; if tg_op='INSERT' then if new.utente_id=auth.uid() then insert into public.notifiche(utente_id,tipo,messaggio) select utente_id,'assistenza_nuova','Hai ricevuto una nuova richiesta di assistenza.' from public.amministratori where ruolo='fondatore'; end if; elsif exists(select 1 from public.amministratori where utente_id=auth.uid() and ruolo='fondatore') then if new.stato='chiusa' and old.stato is distinct from new.stato then insert into public.notifiche(utente_id,tipo,messaggio) values(new.utente_id,'assistenza_chiusa','La tua richiesta di assistenza è stata chiusa.'); elsif new.risposta is not null and new.risposta is distinct from old.risposta then insert into public.notifiche(utente_id,tipo,messaggio) values(new.utente_id,'assistenza_risposta','Hai ricevuto una risposta alla tua richiesta di assistenza.'); end if; end if; return new; end; $$;


--
-- Name: notifica_commento_solidale(); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.notifica_commento_solidale() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$ begin if auth.uid() is not null and new.autore_id=auth.uid() and new.nascosto is not true then insert into public.notifiche(utente_id,tipo,messaggio,annuncio_id) select a.autore_id,'solidale_commento','Hai ricevuto un nuovo commento al tuo annuncio «'||a.titolo||'».',a.id from public.annunci_solidali a where a.id=new.annuncio_id and a.stato='pubblicato' and a.autore_id<>new.autore_id; end if; return new; end; $$;


--
-- Name: notifica_revisione_solidale(); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.notifica_revisione_solidale() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$ begin if auth.uid() is not null and exists(select 1 from public.amministratori where utente_id=auth.uid()) and old.stato='in_revisione' and new.stato in ('pubblicato','rifiutato') then insert into public.notifiche(utente_id,tipo,messaggio,annuncio_id) values(new.autore_id,case when new.stato='pubblicato' then 'solidale_approvato' else 'solidale_rifiutato' end,case when new.stato='pubblicato' then 'Il tuo annuncio «'||new.titolo||'» è stato approvato e pubblicato nella bacheca Solidale.' else 'Il tuo annuncio «'||new.titolo||'» non è stato approvato. Consulta le regole della community prima di inviarne uno nuovo.' end,new.id); end if; return new; end; $$;


--
-- Name: registra_evento_prenotazione(); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.registra_evento_prenotazione() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$ begin if TG_OP='INSERT' then insert into public.eventi_prenotazione(prenotazione_id,autore_id,stato,avvenuto_il) values(new.id,auth.uid(),new.stato,new.created_at); elsif old.stato is distinct from new.stato then insert into public.eventi_prenotazione(prenotazione_id,autore_id,stato) values(new.id,auth.uid(),new.stato); end if; return new; end; $$;


--
-- Name: registra_intervento_admin(); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.registra_intervento_admin() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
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


--
-- Name: risolvi_comune_solidale(text); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.risolvi_comune_solidale(p_testo text) RETURNS TABLE(nome text, provincia text, lat double precision, lon double precision)
    LANGUAGE sql STABLE
    SET search_path TO ''
    AS $_$
with parsed as (
 select regexp_match(btrim(p_testo), '^(.+?)\s*(?:\(([[:alpha:]]{2})\)|,\s*([[:alpha:]]{2}))$') m
), key as (
 select regexp_replace(normalize(lower(btrim(coalesce(m[1],p_testo))), NFD), U&'[\0300-\036f]', '', 'g') as nome_norm, upper(coalesce(m[2],m[3])) as prov from parsed
), alias(old_name,prov,new_name) as (
 values ('lirio','PV','montalto pavese'),('castegnero','VI','castegnero nanto'),('nanto','VI','castegnero nanto')
), found as (
 select c.nome,c.provincia,c.lat,c.lon,count(*) over() as n
 from private.comuni_italiani c cross join key k
 left join alias a on a.old_name=k.nome_norm and (k.prov is null or k.prov=a.prov)
 where c.nome_norm=coalesce(a.new_name,k.nome_norm) and (coalesce(a.prov,k.prov) is null or c.provincia=coalesce(a.prov,k.prov))
)
select f.nome,f.provincia,f.lat,f.lon from found f where f.n=1
$_$;


--
-- Name: verifica_assistenza_prenotazione(); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.verifica_assistenza_prenotazione() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
declare p public.prenotazioni%rowtype;
begin
 if new.prenotazione_id is null then return new; end if;
 select * into p from public.prenotazioni where id=new.prenotazione_id for update;
 if not found or auth.uid() is null or new.utente_id is distinct from auth.uid() or (auth.uid() is distinct from p.proprietario_id and auth.uid() is distinct from p.custode_id) then raise exception 'Prenotazione non disponibile' using errcode='42501'; end if;
 if p.stato not in ('accettata','completata') then raise exception 'Prenotazione non idonea alla richiesta collegata'; end if;
 return new;
end; $$;


--
-- Name: verifica_collaboratore_attivo(); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.verifica_collaboratore_attivo() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
begin
 perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(new.utente_id::text,173));
 if private.account_sospeso(new.utente_id) then raise exception 'Riattivare prima il collaboratore'; end if;
 return new;
end; $$;


--
-- Name: verifica_fondatore_commento(); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.verifica_fondatore_commento() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$ begin new.fondatore_verificato := exists(select 1 from public.amministratori a where a.utente_id=new.autore_id and a.ruolo='fondatore'); return new; end; $$;


--
-- Name: verifica_foto_annuncio_pubblicato(); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.verifica_foto_annuncio_pubblicato() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
begin
 if new.stato='pubblicato' and old.stato is distinct from new.stato and new.foto
 and not exists(select 1 from storage.objects o where o.bucket_id='foto-solidali'
 and o.name=new.autore_id::text||'/'||new.id::text) then
 raise exception 'Foto non disponibile: impossibile approvare l’annuncio';
 end if;
 return new;
end; $$;


--
-- Name: verifica_indisponibilita_prenotazione(); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.verifica_indisponibilita_prenotazione() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$ begin if TG_OP='INSERT' or new.stato='accettata' then perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(new.custode_id::text,0)); if exists(select 1 from public.indisponibilita_custodi i where i.custode_id=new.custode_id and i.data_inizio<=new.data_fine and i.data_fine>=new.data_inizio) then raise exception 'Il custode non è disponibile nelle date selezionate.' using errcode='23514'; end if; end if; return new; end; $$;


--
-- Name: verifica_periodo_indisponibile(); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.verifica_periodo_indisponibile() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$ begin perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(new.custode_id::text,0)); if exists(select 1 from public.prenotazioni p where p.custode_id=new.custode_id and p.stato='accettata' and p.data_inizio<=new.data_fine and p.data_fine>=new.data_inizio) then raise exception 'Periodo sovrapposto a una prenotazione accettata.' using errcode='23514'; end if; return new; end; $$;


--
-- Name: verifica_sospensione_attivita(); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.verifica_sospensione_attivita() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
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


--
-- Name: cerca_annunci_solidali(text, text, text, integer, uuid); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.cerca_annunci_solidali(p_categoria text DEFAULT 'tutti'::text, p_raggio text DEFAULT 'tutti'::text, p_stato text DEFAULT 'tutti'::text, p_pagina integer DEFAULT 0, p_target uuid DEFAULT NULL::uuid) RETURNS jsonb
    LANGUAGE sql STABLE
    SET search_path TO ''
    AS $$
with origine as materialized (
 select c.* from public.profili p cross join lateral private.risolvi_comune_solidale(p.comune) c where p.id=(select auth.uid())
), candidati as materialized (
 select a.id,a.autore_id,a.categoria,a.titolo,a.comune,a.descrizione,a.foto,a.stato,a.created_at
 from public.annunci_solidali a
 where (select auth.uid()) is not null
 and (p_target is null or a.id=p_target)
 and (
 (p_categoria='miei' and a.autore_id=(select auth.uid()) and (p_stato='tutti' or a.stato=p_stato))
 or (p_categoria in ('tutti','smarrito','aiuto','adozione') and a.stato='pubblicato' and (p_categoria='tutti' or a.categoria=p_categoria))
 )
), distanze as materialized (
 select a.*,
 case when o.lat is not null and c.lat is not null then
 6371*2*asin(sqrt(least(1::double precision,greatest(0::double precision,
 power(sin(radians(c.lat-o.lat)/2),2)+cos(radians(o.lat))*cos(radians(c.lat))*power(sin(radians(c.lon-o.lon)/2),2)
 )))) end as km,
 (c.nome=o.nome and c.provincia=o.provincia) as stesso_comune
 from candidati a left join origine o on true
 left join lateral private.risolvi_comune_solidale(a.comune) c on p_categoria<>'miei' and p_raggio<>'italia'
), ordinati as (
 select d.*,case when p_categoria='miei' or p_raggio='italia' then 0 when stesso_comune then 0 when km<=10 then 1 when km<=25 then 2 when km<=50 then 3 when km<=100 then 4 when km is not null then 5 else 6 end as fascia
 from distanze d
 where p_target is not null or p_categoria='miei' or p_raggio in ('tutti','italia') or
 (p_raggio in ('10','25','50','100') and km<=case p_raggio when '10' then 10 when '25' then 25 when '50' then 50 when '100' then 100 end)
), pagina as materialized (
 select * from ordinati order by fascia,created_at desc,id desc
 limit 21 offset (greatest(coalesce(p_pagina,0),0)::bigint*20)
)
select jsonb_build_object('origine', (select nome||' ('||provincia||')' from origine),
 'altri',(select count(*)>20 from pagina),
 'annunci',coalesce((select jsonb_agg(to_jsonb(x)-'fascia'-'stesso_comune' order by x.fascia,x.created_at desc,x.id desc) from (select * from pagina order by fascia,created_at desc,id desc limit 20) x),'[]'::jsonb))
$$;


--
-- Name: cerca_custodi_disponibili(text, date, date); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.cerca_custodi_disponibili(p_comune text, p_inizio date, p_fine date) RETURNS TABLE(id uuid, nome text, comune text, animali text, servizio text, descrizione text)
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$ select c.id,c.nome,c.comune,c.animali,c.servizio,c.descrizione from public.custodi_ricerca c where auth.uid() is not null and c.id<>auth.uid() and lower(trim(c.comune))=lower(trim(p_comune)) and p_inizio is not null and p_fine>=p_inizio and not exists(select 1 from public.indisponibilita_custodi i where i.custode_id=c.id and i.data_inizio<=p_fine and i.data_fine>=p_inizio) and not exists(select 1 from public.prenotazioni p where p.custode_id=c.id and p.stato='accettata' and p.data_inizio<=p_fine and p.data_fine>=p_inizio); $$;


--
-- Name: cerca_custodi_geografici(text[], integer, date, date, integer); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.cerca_custodi_geografici(p_comuni text[], p_raggio integer DEFAULT 0, p_inizio date DEFAULT NULL::date, p_fine date DEFAULT NULL::date, p_pagina integer DEFAULT 0) RETURNS jsonb
    LANGUAGE sql STABLE
    SET search_path TO ''
    AS $$
with richiesti as materialized (
select distinct btrim(v) as testo from unnest(p_comuni) v where btrim(v)<>''
), origini as materialized (
select r.testo,c.* from richiesti r left join lateral private.risolvi_comune_solidale(r.testo)c on true
), controllo as (
select (select auth.uid()) is not null
and cardinality(p_comuni) between 1 and 10
and p_raggio in (0,5,10,20,50)
and (p_raggio=0 or (select count(*) from origini)=1)
and ((p_inizio is null and p_fine is null) or (p_inizio is not null and p_fine is not null and p_fine>=p_inizio))
and exists(select 1 from origini)
and not exists(select 1 from origini where nome is null) as valido
), candidati as materialized (
select c.id,c.nome,c.comune,c.animali,c.servizio,c.descrizione,g.nome||' ('||g.provincia||')' as comune_mappa,
d.km
from public.custodi_ricerca c
cross join lateral private.risolvi_comune_solidale(c.comune) g
cross join lateral (
select min(6371*2*asin(sqrt(least(1::double precision,greatest(0::double precision,
power(sin(radians(g.lat-o.lat)/2),2)+cos(radians(g.lat))*cos(radians(o.lat))*power(sin(radians(g.lon-o.lon)/2),2)
))))) as km, bool_or(g.nome=o.nome and g.provincia=o.provincia) as stesso
from origini o
) d
where (select valido from controllo) and c.id<>(select auth.uid())
and ((p_raggio=0 and d.stesso) or (p_raggio>0 and d.km<=p_raggio))
), disponibili as materialized (
select distinct v.id from (select distinct comune from candidati) c
cross join lateral public.cerca_custodi_disponibili(c.comune,p_inizio,p_fine) v
where p_inizio is not null
), pagina as materialized (
select c.* from candidati c
where p_inizio is null or exists(select 1 from disponibili d where d.id=c.id)
order by c.km,c.nome nulls last,c.id limit 21 offset (greatest(coalesce(p_pagina,0),0)::bigint*20)
)
select jsonb_build_object(
'valido',(select coalesce(valido,false) from controllo),
'non_riconosciuti',coalesce((select jsonb_agg(testo order by testo) from origini where nome is null),'[]'::jsonb),
'origini',coalesce((select jsonb_agg(distinct nome||' ('||provincia||')') from origini where nome is not null),'[]'::jsonb),
'altri',(select count(*)>20 from pagina),
'custodi',coalesce((select jsonb_agg(to_jsonb(x) order by x.km,x.nome nulls last,x.id) from (select * from pagina order by km,nome nulls last,id limit 20)x),'[]'::jsonb))
$$;


--
-- Name: dettagli_prenotazioni_inviate(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.dettagli_prenotazioni_inviate() RETURNS TABLE(prenotazione_id uuid, nome_custode text, comune_custode text)
    LANGUAGE sql SECURITY DEFINER
    SET search_path TO ''
    AS $$
  select
    p.id as prenotazione_id,
    c.nome::text as nome_custode,
    c.comune::text as comune_custode
  from public.prenotazioni p
  left join public.profili c
    on c.id = p.custode_id
  where p.proprietario_id = (select auth.uid());
$$;


--
-- Name: dettagli_prenotazioni_ricevute(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.dettagli_prenotazioni_ricevute() RETURNS TABLE(prenotazione_id uuid, nome_animale text, nome_proprietario text, comune_proprietario text)
    LANGUAGE sql SECURITY DEFINER
    SET search_path TO ''
    AS $$
  select
    p.id,
    a.nome,
    pr.nome,
    pr.comune
  from public.prenotazioni p
  left join public.animali a
    on a.id = p.animale_id
   and a.proprietario_id = p.proprietario_id
  left join public.profili pr
    on pr.id = p.proprietario_id
  where p.custode_id = (select auth.uid())
$$;


--
-- Name: elenco_collaboratori(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.elenco_collaboratori() RETURNS TABLE(email text, ruolo text)
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$ select u.email::text,a.ruolo from public.amministratori a join auth.users u on u.id=a.utente_id where exists(select 1 from public.amministratori f where f.utente_id=auth.uid() and f.ruolo='fondatore') order by a.ruolo,u.email $$;


--
-- Name: elenco_conversazioni(integer); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.elenco_conversazioni(p_pagina integer DEFAULT 0) RETURNS TABLE(interlocutore uuid, mittente_id uuid, testo text, created_at timestamp with time zone)
    LANGUAGE sql STABLE
    SET search_path TO ''
    AS $$
with mie as (
 select m.id,case when m.mittente_id=(select auth.uid()) then m.destinatario_id else m.mittente_id end as altro,m.mittente_id,left(m.testo,180) as testo,m.created_at
 from public.messaggi m
 where (select auth.uid()) is not null and ((select auth.uid())=m.mittente_id or (select auth.uid())=m.destinatario_id)
), ultime as (
 select distinct on (altro) altro,mie.mittente_id,mie.testo,mie.created_at,id
 from mie order by altro,mie.created_at desc nulls last,id desc
)
select altro,ultime.mittente_id,ultime.testo,ultime.created_at from ultime
order by ultime.created_at desc nulls last,id desc
limit 21 offset (greatest(coalesce(p_pagina,0),0)::bigint*20);
$$;


--
-- Name: gestisci_collaboratore(text, text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.gestisci_collaboratore(p_email text, p_ruolo text) RETURNS void
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$ declare v_id uuid; v_old text; begin if not exists(select 1 from public.amministratori where utente_id=auth.uid() and ruolo='fondatore') then raise exception 'Accesso negato'; end if; if p_ruolo is null or p_ruolo not in ('amministratore','moderatore','revoca') then raise exception 'Ruolo non valido'; end if; select id into v_id from auth.users where lower(email)=lower(trim(p_email)) and email_confirmed_at is not null; if v_id is null or v_id=auth.uid() then raise exception 'Account non disponibile'; end if; select ruolo into v_old from public.amministratori where utente_id=v_id; if v_old='fondatore' then raise exception 'Ruolo protetto'; end if; if p_ruolo='revoca' then delete from public.amministratori where utente_id=v_id and ruolo<>'fondatore'; else insert into public.amministratori(utente_id,ruolo) values(v_id,p_ruolo) on conflict(utente_id) do update set ruolo=excluded.ruolo where amministratori.ruolo<>'fondatore'; end if; insert into public.registro_ruoli(attore,destinatario,ruolo_precedente,ruolo_nuovo) values(auth.uid(),v_id,v_old,nullif(p_ruolo,'revoca')); end $$;


--
-- Name: gestisci_sospensione(uuid, boolean, text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.gestisci_sospensione(p_id uuid, p_attiva boolean, p_motivo text) RETURNS void
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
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


--
-- Name: gestisci_stato_prenotazione(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.gestisci_stato_prenotazione() RETURNS trigger
    LANGUAGE plpgsql
    SET search_path TO ''
    AS $$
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


--
-- Name: nascondi_annuncio(uuid, text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.nascondi_annuncio(p_id uuid, p_nota text) RETURNS void
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$ begin if not exists(select 1 from public.amministratori where utente_id=auth.uid()) then raise exception 'Accesso negato'; end if; if char_length(trim(coalesce(p_nota,''))) not between 1 and 1000 then raise exception 'Motivazione obbligatoria'; end if; update public.annunci_solidali set stato='rifiutato' where id=p_id and stato='pubblicato'; if not found then raise exception 'Annuncio non disponibile'; end if; insert into public.registro_moderazione(annuncio_id,attore,azione,motivazione) values(p_id,auth.uid(),'annuncio_nascosto',trim(p_nota)); end $$;


--
-- Name: nascondi_commento(uuid, text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.nascondi_commento(p_id uuid, p_nota text) RETURNS void
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$ declare v_annuncio uuid; begin if not exists(select 1 from public.amministratori where utente_id=auth.uid()) then raise exception 'Accesso negato'; end if; if char_length(trim(coalesce(p_nota,''))) not between 1 and 1000 then raise exception 'Motivazione obbligatoria'; end if; update public.commenti_solidali set nascosto=true where id=p_id and not nascosto returning annuncio_id into v_annuncio; if not found then raise exception 'Commento non disponibile'; end if; insert into public.registro_moderazione(annuncio_id,attore,azione,motivazione) values(v_annuncio,auth.uid(),'commento_nascosto:'||p_id::text,trim(p_nota)); end $$;


--
-- Name: notifica_nuova_prenotazione(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.notifica_nuova_prenotazione() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
BEGIN
  INSERT INTO public.notifiche
    (utente_id, tipo, messaggio, letta)
  VALUES
    (
      NEW.custode_id,
      'nuova_prenotazione',
      'Hai ricevuto una nuova richiesta di prenotazione.',
      false
    );

  RETURN NEW;
END;
$$;


--
-- Name: notifica_risposta_prenotazione(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.notifica_risposta_prenotazione() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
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
$$;


--
-- Name: revisiona_segnalazione(uuid, text, text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.revisiona_segnalazione(p_id uuid, p_esito text, p_nota text) RETURNS void
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$ begin if not exists(select 1 from public.amministratori where utente_id=auth.uid()) then raise exception 'Accesso negato'; end if; if p_esito is null or p_esito not in ('archiviata','intervento') or char_length(trim(coalesce(p_nota,''))) not between 1 and 1000 then raise exception 'Esito o nota non validi'; end if; update public.segnalazioni_solidali set esito=p_esito,revisore_id=auth.uid(),revisionata_at=now(),nota_revisione=trim(p_nota) where id=p_id and esito='in_attesa'; if not found then raise exception 'Segnalazione non disponibile'; end if; end $$;


--
-- Name: risolvi_custodia_non_svolta(uuid, text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.risolvi_custodia_non_svolta(p_richiesta uuid, p_motivo text) RETURNS void
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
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


--
-- Name: risorse_piattaforma(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.risorse_piattaforma() RETURNS jsonb
    LANGUAGE plpgsql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $_$
begin
 if auth.uid() is null or not exists(select 1 from public.amministratori where utente_id=auth.uid() and ruolo='fondatore') then raise exception 'Accesso negato' using errcode='42501'; end if;
 return jsonb_build_object(
 'database_bytes',pg_catalog.pg_database_size(pg_catalog.current_database()),
 'storage_bytes',(select coalesce(sum(case when metadata->>'size' ~ '^[0-9]+$' then (metadata->>'size')::bigint else 0 end),0) from storage.objects),
 'oggetti',(select count(*) from storage.objects),
 'account',(select count(*) from auth.users),
 'oggetti_senza_misura',(select count(*) from storage.objects where not coalesce(metadata->>'size' ~ '^[0-9]+$',false)),
 'rilevato_il',statement_timestamp());
end; $_$;


--
-- Name: rls_auto_enable(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE OR REPLACE FUNCTION public.rls_auto_enable() RETURNS event_trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'pg_catalog'
    AS $$
DECLARE
  cmd record;
  tbl name;
BEGIN
  FOR cmd IN
    SELECT *
    FROM pg_event_trigger_ddl_commands()
    WHERE command_tag IN ('CREATE TABLE', 'CREATE TABLE AS', 'SELECT INTO')
      AND object_type IN ('table','partitioned table')
  LOOP
     IF cmd.schema_name IS NOT NULL AND cmd.schema_name IN ('public') AND cmd.schema_name NOT IN ('pg_catalog','information_schema') AND cmd.schema_name NOT LIKE 'pg_toast%' AND cmd.schema_name NOT LIKE 'pg_temp%' THEN
      BEGIN
        SELECT c.relname INTO tbl FROM pg_catalog.pg_class c WHERE c.oid = cmd.objid;
        EXECUTE format('alter table if exists %I.%I enable row level security', cmd.schema_name, tbl);
        RAISE LOG 'rls_auto_enable: enabled RLS on %', cmd.object_identity;
      EXCEPTION
        WHEN OTHERS THEN
          RAISE LOG 'rls_auto_enable: failed to enable RLS on %', cmd.object_identity;
      END;
     ELSE
        RAISE LOG 'rls_auto_enable: skip % (either system schema or not in enforced list: %.)', cmd.object_identity, cmd.schema_name;
     END IF;
  END LOOP;
END;
$$;


--
-- Name: sincronizza_nome_chat(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.sincronizza_nome_chat() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
begin
  insert into public.nomi_chat (utente_id, nome)
  values (new.id, new.nome)
  on conflict (utente_id)
  do update set nome = excluded.nome;

  return new;
end;
$$;


--
-- Name: stato_mia_sospensione(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.stato_mia_sospensione() RETURNS boolean
    LANGUAGE sql STABLE
    SET search_path TO ''
    AS $$
 select private.account_sospeso(auth.uid());
$$;


--
-- Name: stato_sospensioni(uuid[]); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.stato_sospensioni(p_ids uuid[]) RETURNS TABLE(utente_id uuid, attiva boolean, motivo text, modificata_il timestamp with time zone)
    LANGUAGE plpgsql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
begin
 if not exists(select 1 from public.amministratori a where a.utente_id=auth.uid() and a.ruolo='fondatore') then raise exception 'Accesso negato' using errcode='42501'; end if;
 if coalesce(cardinality(p_ids),0)>100 then raise exception 'Troppi account'; end if;
 return query select s.utente_id,s.attiva,s.motivo,s.modificata_il from private.sospensioni_account s where s.utente_id=any(p_ids);
end;
$$;


--
-- Name: storico_interventi_admin(bigint); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.storico_interventi_admin(p_prima_di bigint DEFAULT NULL::bigint) RETURNS TABLE(id bigint, attore uuid, ruolo text, area text, elemento_id uuid, prima text, dopo text, avvenuto_il timestamp with time zone)
    LANGUAGE plpgsql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
begin
 if not exists(select 1 from public.amministratori a where a.utente_id=auth.uid() and a.ruolo='fondatore') then raise exception 'Accesso negato' using errcode='42501'; end if;
 return query select s.id,s.attore,s.ruolo,s.area,s.elemento_id,s.prima,s.dopo,s.avvenuto_il
 from private.storico_interventi s where p_prima_di is null or s.id<p_prima_di order by s.id desc limit 30;
end; $$;


--
-- Name: suggerisci_comuni_italiani(text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.suggerisci_comuni_italiani(p_testo text) RETURNS TABLE(nome text, provincia text)
    LANGUAGE sql STABLE
    SET search_path TO ''
    AS $$
with key as (
 select regexp_replace(normalize(lower(btrim(p_testo)), NFD),U&'[\0300-\036f]','','g') q
), alias(old_name,prov,new_name) as (
 values ('lirio','PV','montalto pavese'),('castegnero','VI','castegnero nanto'),('nanto','VI','castegnero nanto')
), candidati as (
 select c.nome,c.provincia,c.nome_norm from private.comuni_italiani c cross join key k
 where starts_with(c.nome_norm,k.q)
 union
 select c.nome,c.provincia,c.nome_norm from private.comuni_italiani c join alias a on c.nome_norm=a.new_name and c.provincia=a.prov cross join key k
 where starts_with(a.old_name,k.q)
)
select c.nome,c.provincia from candidati c
where (select auth.uid()) is not null and length(btrim(p_testo)) between 2 and 100
order by c.nome_norm,c.provincia limit 20
$$;


--
-- Name: valutazioni_custodi(uuid[]); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.valutazioni_custodi(p_ids uuid[]) RETURNS TABLE(custode_id uuid, media numeric, numero bigint)
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$ select r.custode_id,round(avg(r.voto),1),count(*) from public.recensioni r where auth.uid() is not null and r.custode_id=any(p_ids) group by r.custode_id; $$;


--
-- Name: verifica_comune_italiano(text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.verifica_comune_italiano(p_testo text) RETURNS text
    LANGUAGE sql STABLE
    SET search_path TO ''
    AS $$
select c.nome||' ('||c.provincia||')' from private.risolvi_comune_solidale(p_testo)c
where (select auth.uid()) is not null and length(btrim(p_testo)) between 2 and 100
$$;


--
-- Name: verifica_dati_assistenza(uuid); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.verifica_dati_assistenza(p_richiesta uuid) RETURNS jsonb
    LANGUAGE plpgsql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$ declare u uuid; begin if auth.uid() is null or not exists(select 1 from public.amministratori where utente_id=auth.uid() and ruolo='fondatore') then raise exception 'Accesso non autorizzato' using errcode='42501'; end if; select utente_id into u from public.richieste_assistenza where id=p_richiesta and categoria='privacy'; if u is null then raise exception 'Richiesta privacy non trovata'; end if; return jsonb_build_object('account_protetto',exists(select 1 from public.amministratori where utente_id=u),'prenotazioni_in_attesa',(select count(*) from public.prenotazioni where (proprietario_id=u or custode_id=u) and stato='in_attesa'),'prenotazioni_accettate_non_terminate',(select count(*) from public.prenotazioni where (proprietario_id=u or custode_id=u) and stato='accettata' and data_fine>=(now() at time zone 'Europe/Rome')::date),'prenotazioni_totali',(select count(*) from public.prenotazioni where proprietario_id=u or custode_id=u),'messaggi',(select count(*) from public.messaggi where mittente_id=u or destinatario_id=u),'animali',(select count(*) from public.animali where proprietario_id=u),'annunci',(select count(*) from public.annunci_solidali where autore_id=u),'recensioni',(select count(*) from public.recensioni where proprietario_id=u or custode_id=u),'segnalazioni_profili',(select count(*) from public.segnalazioni where autore_id=u or segnalato_id=u),'foto',(select count(*) from storage.objects where bucket_id in ('foto-animali','foto-custodi','avatar-utenti','foto-solidali') and split_part(name,'/',1)=u::text)); end; $$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: comuni_italiani; Type: TABLE; Schema: private; Owner: -
--

CREATE TABLE private.comuni_italiani (
    nome text NOT NULL,
    provincia text NOT NULL,
    nome_norm text NOT NULL,
    lat double precision NOT NULL,
    lon double precision NOT NULL,
    CONSTRAINT comuni_italiani_lat_check CHECK (((lat >= ('-90'::integer)::double precision) AND (lat <= (90)::double precision))),
    CONSTRAINT comuni_italiani_lon_check CHECK (((lon >= ('-180'::integer)::double precision) AND (lon <= (180)::double precision)))
);


--
-- Name: limiti_attivita; Type: TABLE; Schema: private; Owner: -
--

CREATE TABLE private.limiti_attivita (
    utente_id uuid NOT NULL,
    categoria text NOT NULL,
    finestra timestamp with time zone NOT NULL,
    totale integer NOT NULL
);


--
-- Name: registro_sospensioni; Type: TABLE; Schema: private; Owner: -
--

CREATE TABLE private.registro_sospensioni (
    id bigint NOT NULL,
    utente_id uuid NOT NULL,
    attore uuid NOT NULL,
    attiva boolean NOT NULL,
    motivo text NOT NULL,
    creato_il timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: registro_sospensioni_id_seq; Type: SEQUENCE; Schema: private; Owner: -
--

ALTER TABLE private.registro_sospensioni ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME private.registro_sospensioni_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: sospensioni_account; Type: TABLE; Schema: private; Owner: -
--

CREATE TABLE private.sospensioni_account (
    utente_id uuid NOT NULL,
    attiva boolean NOT NULL,
    motivo text NOT NULL,
    modificata_il timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT sospensioni_account_motivo_check CHECK (((char_length(btrim(motivo)) >= 1) AND (char_length(btrim(motivo)) <= 1000)))
);


--
-- Name: storico_interventi; Type: TABLE; Schema: private; Owner: -
--

CREATE TABLE private.storico_interventi (
    id bigint NOT NULL,
    attore uuid NOT NULL,
    ruolo text NOT NULL,
    area text NOT NULL,
    elemento_id uuid NOT NULL,
    prima text NOT NULL,
    dopo text NOT NULL,
    avvenuto_il timestamp with time zone DEFAULT clock_timestamp() NOT NULL
);


--
-- Name: storico_interventi_id_seq; Type: SEQUENCE; Schema: private; Owner: -
--

ALTER TABLE private.storico_interventi ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME private.storico_interventi_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: amministratori; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.amministratori (
    utente_id uuid NOT NULL,
    ruolo text DEFAULT 'amministratore'::text NOT NULL,
    CONSTRAINT amministratori_ruolo_check CHECK ((ruolo = ANY (ARRAY['fondatore'::text, 'amministratore'::text, 'moderatore'::text])))
);


--
-- Name: animali; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.animali (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    proprietario_id uuid DEFAULT auth.uid(),
    nome text,
    specie text,
    eta text,
    peso double precision,
    carattere text,
    esigenze text,
    foto_url text
);


--
-- Name: annunci_solidali; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.annunci_solidali (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    autore_id uuid DEFAULT auth.uid() NOT NULL,
    categoria text NOT NULL,
    titolo text NOT NULL,
    comune text NOT NULL,
    descrizione text NOT NULL,
    foto boolean DEFAULT false NOT NULL,
    stato text DEFAULT 'in_revisione'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT annunci_solidali_categoria_check CHECK ((categoria = ANY (ARRAY['smarrito'::text, 'aiuto'::text, 'adozione'::text]))),
    CONSTRAINT annunci_solidali_comune_check CHECK (((char_length(TRIM(BOTH FROM comune)) >= 2) AND (char_length(TRIM(BOTH FROM comune)) <= 100))),
    CONSTRAINT annunci_solidali_descrizione_check CHECK (((char_length(TRIM(BOTH FROM descrizione)) >= 10) AND (char_length(TRIM(BOTH FROM descrizione)) <= 2000))),
    CONSTRAINT annunci_solidali_stato_check CHECK ((stato = ANY (ARRAY['in_revisione'::text, 'pubblicato'::text, 'risolto'::text, 'rifiutato'::text]))),
    CONSTRAINT annunci_solidali_titolo_check CHECK (((char_length(TRIM(BOTH FROM titolo)) >= 3) AND (char_length(TRIM(BOTH FROM titolo)) <= 100)))
);


--
-- Name: avatar_utenti; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.avatar_utenti (
    utente_id uuid NOT NULL,
    simbolo text DEFAULT '👤'::text NOT NULL,
    CONSTRAINT avatar_utenti_simbolo_check CHECK ((simbolo = ANY (ARRAY['👤'::text, '🐶'::text, '🐱'::text, '🐾'::text, '🦋'::text, '🌻'::text, '🌳'::text, '🌈'::text, 'foto'::text, 'citta:Roma'::text, 'citta:Milano'::text, 'citta:Torino'::text, 'citta:Taranto'::text, 'citta:Bari'::text, 'citta:Cagliari'::text, 'citta:Napoli'::text, 'citta:Palermo'::text, 'citta:Firenze'::text, 'citta:Venezia'::text, 'citta:Bologna'::text, 'citta:Genova'::text, 'citta:Verona'::text, 'citta:Bergamo'::text, 'citta:Brescia'::text, 'citta:Lecce'::text, 'citta:Catania'::text, 'citta:Messina'::text, 'citta:Trieste'::text, 'citta:Ancona'::text, 'citta:Perugia'::text, 'citta:Pescara'::text, 'citta:Reggio Calabria'::text, 'citta:Trento'::text, 'citta:Bolzano'::text, 'citta:Aosta'::text, 'citta:Potenza'::text, 'citta:Campobasso'::text, 'citta:L''Aquila'::text, 'citta:Parma'::text, 'citta:Modena'::text, 'citta:Padova'::text, 'citta:Salerno'::text])))
);


--
-- Name: commenti_solidali; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.commenti_solidali (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    annuncio_id uuid NOT NULL,
    autore_id uuid DEFAULT auth.uid() NOT NULL,
    testo text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    nascosto boolean DEFAULT false NOT NULL,
    fondatore_verificato boolean DEFAULT false NOT NULL,
    CONSTRAINT commenti_solidali_testo_check CHECK (((char_length(TRIM(BOTH FROM testo)) >= 1) AND (char_length(TRIM(BOTH FROM testo)) <= 1000)))
);


--
-- Name: nomi_chat; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.nomi_chat (
    utente_id uuid NOT NULL,
    nome text NOT NULL
);


--
-- Name: profili_custodi; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.profili_custodi (
    id uuid DEFAULT auth.uid() NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    animali text,
    taglie_cani text,
    servizio text,
    descrizione text,
    comune text
);


--
-- Name: custodi_ricerca; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.custodi_ricerca WITH (security_invoker='true') AS
 SELECT c.animali,
    c.taglie_cani,
    c.servizio,
    c.descrizione,
    c.comune,
    c.id,
    p.nome
   FROM (public.profili_custodi c
     LEFT JOIN public.nomi_chat p ON ((c.id = p.utente_id)))
  WHERE (NOT private.account_sospeso(c.id));


--
-- Name: eventi_prenotazione; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.eventi_prenotazione (
    id bigint NOT NULL,
    prenotazione_id uuid NOT NULL,
    autore_id uuid,
    stato text NOT NULL,
    avvenuto_il timestamp with time zone DEFAULT clock_timestamp() NOT NULL
);


--
-- Name: eventi_prenotazione_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.eventi_prenotazione ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.eventi_prenotazione_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: indisponibilita_custodi; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.indisponibilita_custodi (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    custode_id uuid NOT NULL,
    data_inizio date NOT NULL,
    data_fine date NOT NULL,
    CONSTRAINT indisponibilita_custodi_check CHECK ((data_fine >= data_inizio))
);


--
-- Name: messaggi; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.messaggi (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    mittente_id uuid NOT NULL,
    destinatario_id uuid NOT NULL,
    testo text NOT NULL,
    creato_il timestamp with time zone DEFAULT now() NOT NULL,
    created_at timestamp with time zone DEFAULT now(),
    CONSTRAINT destinatario_diverso_mittente CHECK ((mittente_id <> destinatario_id)),
    CONSTRAINT messaggi_testo_check CHECK (((char_length(testo) >= 1) AND (char_length(testo) <= 2000)))
);


--
-- Name: moderatori; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.moderatori (
    utente_id uuid NOT NULL
);


--
-- Name: notifiche; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.notifiche (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    utente_id uuid,
    tipo text,
    messaggio text,
    letta boolean DEFAULT false,
    annuncio_id uuid
);


--
-- Name: prenotazioni; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.prenotazioni (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    proprietario_id uuid NOT NULL,
    custode_id uuid NOT NULL,
    animale_id uuid,
    data_inizio date NOT NULL,
    data_fine date NOT NULL,
    servizio text NOT NULL,
    note text,
    stato text DEFAULT 'in_attesa'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT prenotazioni_check CHECK ((data_fine >= data_inizio)),
    CONSTRAINT prenotazioni_check1 CHECK ((proprietario_id <> custode_id)),
    CONSTRAINT prenotazioni_stato_check CHECK ((stato = ANY (ARRAY['in_attesa'::text, 'accettata'::text, 'rifiutata'::text, 'annullata'::text, 'completata'::text, 'non_svolta'::text])))
);


--
-- Name: prenotazioni_nascoste; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.prenotazioni_nascoste (
    utente_id uuid NOT NULL,
    prenotazione_id uuid NOT NULL
);


--
-- Name: profili; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.profili (
    id uuid DEFAULT auth.uid() NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    nome text,
    comune text,
    ruolo text,
    telefono text
);


--
-- Name: TABLE profili; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.profili IS 'Profili dei proprietari di animali e dei custodi di Angel Zampetta Amica.';


--
-- Name: recensioni; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.recensioni (
    prenotazione_id uuid NOT NULL,
    proprietario_id uuid NOT NULL,
    custode_id uuid NOT NULL,
    voto integer NOT NULL,
    commento text DEFAULT ''::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT recensioni_commento_check CHECK ((char_length(commento) <= 1000)),
    CONSTRAINT recensioni_voto_check CHECK (((voto >= 1) AND (voto <= 5)))
);


--
-- Name: registro_moderazione; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.registro_moderazione (
    id bigint NOT NULL,
    annuncio_id uuid NOT NULL,
    attore uuid NOT NULL,
    azione text NOT NULL,
    motivazione text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: registro_moderazione_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.registro_moderazione ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.registro_moderazione_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: registro_ruoli; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.registro_ruoli (
    id bigint NOT NULL,
    attore uuid NOT NULL,
    destinatario uuid NOT NULL,
    ruolo_precedente text,
    ruolo_nuovo text,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: registro_ruoli_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.registro_ruoli ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.registro_ruoli_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: richieste_assistenza; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.richieste_assistenza (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    utente_id uuid DEFAULT auth.uid() NOT NULL,
    categoria text NOT NULL,
    testo text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    stato text DEFAULT 'aperta'::text NOT NULL,
    risposta text,
    risposto_il timestamp with time zone,
    prenotazione_id uuid,
    tipo_problema text,
    CONSTRAINT assistenza_collegamento_check CHECK ((((prenotazione_id IS NULL) AND (tipo_problema IS NULL)) OR ((prenotazione_id IS NOT NULL) AND (tipo_problema IS NOT NULL) AND (categoria = 'prenotazioni'::text)))),
    CONSTRAINT richieste_assistenza_categoria_check CHECK ((categoria = ANY (ARRAY['accesso'::text, 'prenotazioni'::text, 'solidale'::text, 'privacy'::text, 'altro'::text]))),
    CONSTRAINT richieste_assistenza_check CHECK (((stato <> 'risposta'::text) OR (risposta IS NOT NULL))),
    CONSTRAINT richieste_assistenza_risposta_check CHECK (((char_length(TRIM(BOTH FROM risposta)) >= 1) AND (char_length(TRIM(BOTH FROM risposta)) <= 3000))),
    CONSTRAINT richieste_assistenza_stato_check CHECK ((stato = ANY (ARRAY['aperta'::text, 'risposta'::text, 'chiusa'::text]))),
    CONSTRAINT richieste_assistenza_testo_check CHECK (((char_length(TRIM(BOTH FROM testo)) >= 10) AND (char_length(TRIM(BOTH FROM testo)) <= 3000))),
    CONSTRAINT richieste_assistenza_tipo_problema_check CHECK ((tipo_problema = ANY (ARRAY['controversia'::text, 'non_svolta'::text, 'urgenza'::text])))
);


--
-- Name: segnalazioni; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.segnalazioni (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    autore_id uuid DEFAULT auth.uid() NOT NULL,
    segnalato_id uuid NOT NULL,
    motivo text NOT NULL,
    dettagli text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    stato text DEFAULT 'nuova'::text NOT NULL,
    CONSTRAINT segnalazioni_check CHECK ((autore_id <> segnalato_id)),
    CONSTRAINT segnalazioni_dettagli_check CHECK (((char_length(TRIM(BOTH FROM dettagli)) >= 10) AND (char_length(TRIM(BOTH FROM dettagli)) <= 2000))),
    CONSTRAINT segnalazioni_motivo_check CHECK ((motivo = ANY (ARRAY['profilo'::text, 'molestie'::text, 'benessere'::text, 'altro'::text]))),
    CONSTRAINT segnalazioni_stato_check CHECK ((stato = ANY (ARRAY['nuova'::text, 'in_esame'::text, 'chiusa'::text])))
);


--
-- Name: segnalazioni_solidali; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.segnalazioni_solidali (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    annuncio_id uuid NOT NULL,
    commento_id uuid,
    segnalante_id uuid DEFAULT auth.uid() NOT NULL,
    motivo text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    esito text DEFAULT 'in_attesa'::text NOT NULL,
    revisore_id uuid,
    revisionata_at timestamp with time zone,
    nota_revisione text,
    CONSTRAINT segnalazioni_solidali_esito_check CHECK ((esito = ANY (ARRAY['in_attesa'::text, 'archiviata'::text, 'intervento'::text]))),
    CONSTRAINT segnalazioni_solidali_motivo_check CHECK ((motivo = ANY (ARRAY['contenuto inappropriato'::text, 'annuncio falso'::text, 'dati personali'::text, 'altro'::text]))),
    CONSTRAINT segnalazioni_solidali_nota_revisione_check CHECK ((char_length(nota_revisione) <= 1000))
);


--
-- Name: comuni_italiani comuni_italiani_pkey; Type: CONSTRAINT; Schema: private; Owner: -
--

ALTER TABLE ONLY private.comuni_italiani
    ADD CONSTRAINT comuni_italiani_pkey PRIMARY KEY (nome, provincia);


--
-- Name: limiti_attivita limiti_attivita_pkey; Type: CONSTRAINT; Schema: private; Owner: -
--

ALTER TABLE ONLY private.limiti_attivita
    ADD CONSTRAINT limiti_attivita_pkey PRIMARY KEY (utente_id, categoria);


--
-- Name: registro_sospensioni registro_sospensioni_pkey; Type: CONSTRAINT; Schema: private; Owner: -
--

ALTER TABLE ONLY private.registro_sospensioni
    ADD CONSTRAINT registro_sospensioni_pkey PRIMARY KEY (id);


--
-- Name: sospensioni_account sospensioni_account_pkey; Type: CONSTRAINT; Schema: private; Owner: -
--

ALTER TABLE ONLY private.sospensioni_account
    ADD CONSTRAINT sospensioni_account_pkey PRIMARY KEY (utente_id);


--
-- Name: storico_interventi storico_interventi_pkey; Type: CONSTRAINT; Schema: private; Owner: -
--

ALTER TABLE ONLY private.storico_interventi
    ADD CONSTRAINT storico_interventi_pkey PRIMARY KEY (id);


--
-- Name: amministratori amministratori_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.amministratori
    ADD CONSTRAINT amministratori_pkey PRIMARY KEY (utente_id);


--
-- Name: animali animali_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.animali
    ADD CONSTRAINT animali_pkey PRIMARY KEY (id);


--
-- Name: annunci_solidali annunci_solidali_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.annunci_solidali
    ADD CONSTRAINT annunci_solidali_pkey PRIMARY KEY (id);


--
-- Name: avatar_utenti avatar_utenti_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.avatar_utenti
    ADD CONSTRAINT avatar_utenti_pkey PRIMARY KEY (utente_id);


--
-- Name: commenti_solidali commenti_solidali_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.commenti_solidali
    ADD CONSTRAINT commenti_solidali_pkey PRIMARY KEY (id);


--
-- Name: eventi_prenotazione eventi_prenotazione_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.eventi_prenotazione
    ADD CONSTRAINT eventi_prenotazione_pkey PRIMARY KEY (id);


--
-- Name: indisponibilita_custodi indisponibilita_custodi_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.indisponibilita_custodi
    ADD CONSTRAINT indisponibilita_custodi_pkey PRIMARY KEY (id);


--
-- Name: messaggi messaggi_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.messaggi
    ADD CONSTRAINT messaggi_pkey PRIMARY KEY (id);


--
-- Name: moderatori moderatori_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.moderatori
    ADD CONSTRAINT moderatori_pkey PRIMARY KEY (utente_id);


--
-- Name: nomi_chat nomi_chat_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.nomi_chat
    ADD CONSTRAINT nomi_chat_pkey PRIMARY KEY (utente_id);


--
-- Name: notifiche notifiche_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notifiche
    ADD CONSTRAINT notifiche_pkey PRIMARY KEY (id);


--
-- Name: prenotazioni prenotazioni_custode_no_overlap; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prenotazioni
    ADD CONSTRAINT prenotazioni_custode_no_overlap EXCLUDE USING gist (custode_id WITH =, daterange(data_inizio, data_fine, '[]'::text) WITH &&) WHERE ((stato = ANY (ARRAY['accettata'::text, 'completata'::text])));


--
-- Name: prenotazioni_nascoste prenotazioni_nascoste_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prenotazioni_nascoste
    ADD CONSTRAINT prenotazioni_nascoste_pkey PRIMARY KEY (utente_id, prenotazione_id);


--
-- Name: prenotazioni prenotazioni_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prenotazioni
    ADD CONSTRAINT prenotazioni_pkey PRIMARY KEY (id);


--
-- Name: profili_custodi profili_custodi_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.profili_custodi
    ADD CONSTRAINT profili_custodi_pkey PRIMARY KEY (id);


--
-- Name: profili profili_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.profili
    ADD CONSTRAINT profili_pkey PRIMARY KEY (id);


--
-- Name: recensioni recensioni_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.recensioni
    ADD CONSTRAINT recensioni_pkey PRIMARY KEY (prenotazione_id);


--
-- Name: registro_moderazione registro_moderazione_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.registro_moderazione
    ADD CONSTRAINT registro_moderazione_pkey PRIMARY KEY (id);


--
-- Name: registro_ruoli registro_ruoli_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.registro_ruoli
    ADD CONSTRAINT registro_ruoli_pkey PRIMARY KEY (id);


--
-- Name: richieste_assistenza richieste_assistenza_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.richieste_assistenza
    ADD CONSTRAINT richieste_assistenza_pkey PRIMARY KEY (id);


--
-- Name: segnalazioni segnalazioni_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.segnalazioni
    ADD CONSTRAINT segnalazioni_pkey PRIMARY KEY (id);


--
-- Name: segnalazioni_solidali segnalazioni_solidali_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.segnalazioni_solidali
    ADD CONSTRAINT segnalazioni_solidali_pkey PRIMARY KEY (id);


--
-- Name: comuni_italiani_nome_norm_idx; Type: INDEX; Schema: private; Owner: -
--

CREATE INDEX comuni_italiani_nome_norm_idx ON private.comuni_italiani USING btree (nome_norm);


--
-- Name: amministratori_unico_fondatore; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX amministratori_unico_fondatore ON public.amministratori USING btree (ruolo) WHERE (ruolo = 'fondatore'::text);


--
-- Name: assistenza_prenotazione_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX assistenza_prenotazione_idx ON public.richieste_assistenza USING btree (prenotazione_id) WHERE (prenotazione_id IS NOT NULL);


--
-- Name: commenti_solidali_annuncio_id_created_at_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX commenti_solidali_annuncio_id_created_at_idx ON public.commenti_solidali USING btree (annuncio_id, created_at);


--
-- Name: idx_annunci_solidali_autore_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_annunci_solidali_autore_id ON public.annunci_solidali USING btree (autore_id);


--
-- Name: idx_assistenza_stato_data; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_assistenza_stato_data ON public.richieste_assistenza USING btree (stato, created_at DESC);


--
-- Name: idx_commenti_solidali_autore_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_commenti_solidali_autore_id ON public.commenti_solidali USING btree (autore_id);


--
-- Name: idx_custodi_comune_normalizzato; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_custodi_comune_normalizzato ON public.profili_custodi USING btree (lower(TRIM(BOTH FROM comune)));


--
-- Name: idx_eventi_prenotazione_prenotazione_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_eventi_prenotazione_prenotazione_id ON public.eventi_prenotazione USING btree (prenotazione_id);


--
-- Name: idx_messaggi_destinatario_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_messaggi_destinatario_id ON public.messaggi USING btree (destinatario_id);


--
-- Name: idx_messaggi_mittente_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_messaggi_mittente_id ON public.messaggi USING btree (mittente_id);


--
-- Name: idx_notifiche_annuncio_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_notifiche_annuncio_id ON public.notifiche USING btree (annuncio_id);


--
-- Name: idx_notifiche_utente_data; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_notifiche_utente_data ON public.notifiche USING btree (utente_id, created_at DESC, id DESC);


--
-- Name: idx_notifiche_utente_letta_data; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_notifiche_utente_letta_data ON public.notifiche USING btree (utente_id, letta, created_at DESC, id DESC);


--
-- Name: idx_prenotazioni_nascoste_prenotazione_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_prenotazioni_nascoste_prenotazione_id ON public.prenotazioni_nascoste USING btree (prenotazione_id);


--
-- Name: idx_prenotazioni_proprietario_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_prenotazioni_proprietario_id ON public.prenotazioni USING btree (proprietario_id);


--
-- Name: idx_segnalazioni_autore_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_segnalazioni_autore_id ON public.segnalazioni USING btree (autore_id);


--
-- Name: idx_segnalazioni_segnalato_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_segnalazioni_segnalato_id ON public.segnalazioni USING btree (segnalato_id);


--
-- Name: idx_segnalazioni_solidali_annuncio_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_segnalazioni_solidali_annuncio_id ON public.segnalazioni_solidali USING btree (annuncio_id);


--
-- Name: idx_segnalazioni_solidali_commento_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_segnalazioni_solidali_commento_id ON public.segnalazioni_solidali USING btree (commento_id);


--
-- Name: idx_solidali_stato_data; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_solidali_stato_data ON public.annunci_solidali USING btree (stato, created_at DESC);


--
-- Name: indisponibilita_custodi_custode_id_data_inizio_data_fine_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX indisponibilita_custodi_custode_id_data_inizio_data_fine_idx ON public.indisponibilita_custodi USING btree (custode_id, data_inizio, data_fine);


--
-- Name: richieste_assistenza_utente_id_created_at_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX richieste_assistenza_utente_id_created_at_idx ON public.richieste_assistenza USING btree (utente_id, created_at DESC);


--
-- Name: segnalazioni_solidali_segnalante_id_annuncio_id_coalesce_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX segnalazioni_solidali_segnalante_id_annuncio_id_coalesce_idx ON public.segnalazioni_solidali USING btree (segnalante_id, annuncio_id, COALESCE(commento_id, '00000000-0000-0000-0000-000000000000'::uuid));


--
-- Name: profili aggiorna_nome_chat; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER aggiorna_nome_chat AFTER INSERT OR UPDATE OF nome ON public.profili FOR EACH ROW EXECUTE FUNCTION public.sincronizza_nome_chat();


--
-- Name: richieste_assistenza assistenza_data; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER assistenza_data BEFORE UPDATE ON public.richieste_assistenza FOR EACH ROW EXECUTE FUNCTION private.assistenza_data_risposta();


--
-- Name: prenotazioni blocca_conclusione_contestata; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER blocca_conclusione_contestata BEFORE UPDATE OF stato ON public.prenotazioni FOR EACH ROW EXECUTE FUNCTION private.blocca_conclusione_contestata();


--
-- Name: prenotazioni controllo_stato_prenotazione; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER controllo_stato_prenotazione BEFORE UPDATE ON public.prenotazioni FOR EACH ROW EXECUTE FUNCTION public.gestisci_stato_prenotazione();


--
-- Name: profili_custodi convalida_comune_custode; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER convalida_comune_custode BEFORE INSERT OR UPDATE OF comune ON public.profili_custodi FOR EACH ROW EXECUTE FUNCTION private.convalida_comune_italiano();


--
-- Name: profili convalida_comune_profilo; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER convalida_comune_profilo BEFORE INSERT OR UPDATE OF comune ON public.profili FOR EACH ROW EXECUTE FUNCTION private.convalida_comune_italiano();


--
-- Name: annunci_solidali convalida_comune_solidale; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER convalida_comune_solidale BEFORE INSERT OR UPDATE OF comune ON public.annunci_solidali FOR EACH ROW EXECUTE FUNCTION private.convalida_comune_italiano();


--
-- Name: prenotazioni data_richiesta_server; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER data_richiesta_server BEFORE INSERT ON public.prenotazioni FOR EACH ROW EXECUTE FUNCTION private.data_richiesta_server();


--
-- Name: animali limite_animali; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER limite_animali BEFORE INSERT ON public.animali FOR EACH ROW EXECUTE FUNCTION private.controlla_frequenza();


--
-- Name: annunci_solidali limite_annunci; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER limite_annunci BEFORE INSERT ON public.annunci_solidali FOR EACH ROW EXECUTE FUNCTION private.controlla_frequenza();


--
-- Name: richieste_assistenza limite_assistenza; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER limite_assistenza BEFORE INSERT ON public.richieste_assistenza FOR EACH ROW EXECUTE FUNCTION private.controlla_frequenza();


--
-- Name: commenti_solidali limite_commenti; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER limite_commenti BEFORE INSERT ON public.commenti_solidali FOR EACH ROW EXECUTE FUNCTION private.controlla_frequenza();


--
-- Name: messaggi limite_messaggi; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER limite_messaggi BEFORE INSERT ON public.messaggi FOR EACH ROW EXECUTE FUNCTION private.controlla_frequenza();


--
-- Name: prenotazioni limite_prenotazioni; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER limite_prenotazioni BEFORE INSERT ON public.prenotazioni FOR EACH ROW EXECUTE FUNCTION private.controlla_frequenza();


--
-- Name: segnalazioni limite_segnalazioni; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER limite_segnalazioni BEFORE INSERT ON public.segnalazioni FOR EACH ROW EXECUTE FUNCTION private.controlla_frequenza();


--
-- Name: segnalazioni_solidali limite_segnalazioni_solidali; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER limite_segnalazioni_solidali BEFORE INSERT ON public.segnalazioni_solidali FOR EACH ROW EXECUTE FUNCTION private.controlla_frequenza();


--
-- Name: richieste_assistenza notifica_assistenza; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER notifica_assistenza AFTER INSERT OR UPDATE ON public.richieste_assistenza FOR EACH ROW EXECUTE FUNCTION private.notifica_assistenza();


--
-- Name: commenti_solidali notifica_commento_solidale; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER notifica_commento_solidale AFTER INSERT ON public.commenti_solidali FOR EACH ROW EXECUTE FUNCTION private.notifica_commento_solidale();


--
-- Name: prenotazioni notifica_nuova_prenotazione; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER notifica_nuova_prenotazione AFTER INSERT ON public.prenotazioni FOR EACH ROW EXECUTE FUNCTION public.notifica_nuova_prenotazione();


--
-- Name: annunci_solidali notifica_revisione_solidale; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER notifica_revisione_solidale AFTER UPDATE OF stato ON public.annunci_solidali FOR EACH ROW WHEN ((old.stato IS DISTINCT FROM new.stato)) EXECUTE FUNCTION private.notifica_revisione_solidale();


--
-- Name: prenotazioni notifica_risposta_prenotazione; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER notifica_risposta_prenotazione AFTER UPDATE OF stato ON public.prenotazioni FOR EACH ROW EXECUTE FUNCTION public.notifica_risposta_prenotazione();


--
-- Name: prenotazioni registra_evento_prenotazione; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER registra_evento_prenotazione AFTER INSERT OR UPDATE OF stato ON public.prenotazioni FOR EACH ROW EXECUTE FUNCTION private.registra_evento_prenotazione();


--
-- Name: animali sospensione_animali; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER sospensione_animali BEFORE INSERT ON public.animali FOR EACH ROW EXECUTE FUNCTION private.verifica_sospensione_attivita();


--
-- Name: annunci_solidali sospensione_annunci; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER sospensione_annunci BEFORE INSERT ON public.annunci_solidali FOR EACH ROW EXECUTE FUNCTION private.verifica_sospensione_attivita();


--
-- Name: commenti_solidali sospensione_commenti; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER sospensione_commenti BEFORE INSERT ON public.commenti_solidali FOR EACH ROW EXECUTE FUNCTION private.verifica_sospensione_attivita();


--
-- Name: profili_custodi sospensione_custodi; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER sospensione_custodi BEFORE INSERT OR UPDATE ON public.profili_custodi FOR EACH ROW EXECUTE FUNCTION private.verifica_sospensione_attivita();


--
-- Name: messaggi sospensione_messaggi; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER sospensione_messaggi BEFORE INSERT ON public.messaggi FOR EACH ROW EXECUTE FUNCTION private.verifica_sospensione_attivita();


--
-- Name: prenotazioni sospensione_prenotazioni; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER sospensione_prenotazioni BEFORE INSERT OR UPDATE OF stato ON public.prenotazioni FOR EACH ROW EXECUTE FUNCTION private.verifica_sospensione_attivita();


--
-- Name: recensioni sospensione_recensioni; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER sospensione_recensioni BEFORE INSERT ON public.recensioni FOR EACH ROW EXECUTE FUNCTION private.verifica_sospensione_attivita();


--
-- Name: annunci_solidali storico_admin_annunci; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER storico_admin_annunci AFTER UPDATE OF stato ON public.annunci_solidali FOR EACH ROW EXECUTE FUNCTION private.registra_intervento_admin();


--
-- Name: richieste_assistenza storico_admin_assistenza; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER storico_admin_assistenza AFTER UPDATE OF stato ON public.richieste_assistenza FOR EACH ROW EXECUTE FUNCTION private.registra_intervento_admin();


--
-- Name: commenti_solidali storico_admin_commenti; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER storico_admin_commenti AFTER UPDATE OF nascosto ON public.commenti_solidali FOR EACH ROW EXECUTE FUNCTION private.registra_intervento_admin();


--
-- Name: segnalazioni storico_admin_profili; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER storico_admin_profili AFTER UPDATE OF stato ON public.segnalazioni FOR EACH ROW EXECUTE FUNCTION private.registra_intervento_admin();


--
-- Name: segnalazioni_solidali storico_admin_segnalazioni; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER storico_admin_segnalazioni AFTER UPDATE OF esito ON public.segnalazioni_solidali FOR EACH ROW EXECUTE FUNCTION private.registra_intervento_admin();


--
-- Name: richieste_assistenza verifica_assistenza_prenotazione; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER verifica_assistenza_prenotazione BEFORE INSERT ON public.richieste_assistenza FOR EACH ROW EXECUTE FUNCTION private.verifica_assistenza_prenotazione();


--
-- Name: amministratori verifica_collaboratore_attivo; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER verifica_collaboratore_attivo BEFORE INSERT OR UPDATE ON public.amministratori FOR EACH ROW EXECUTE FUNCTION private.verifica_collaboratore_attivo();


--
-- Name: commenti_solidali verifica_fondatore_commento; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER verifica_fondatore_commento BEFORE INSERT OR UPDATE ON public.commenti_solidali FOR EACH ROW EXECUTE FUNCTION private.verifica_fondatore_commento();


--
-- Name: annunci_solidali verifica_foto_annuncio_pubblicato; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER verifica_foto_annuncio_pubblicato BEFORE UPDATE OF stato ON public.annunci_solidali FOR EACH ROW EXECUTE FUNCTION private.verifica_foto_annuncio_pubblicato();


--
-- Name: prenotazioni verifica_indisponibilita_prenotazione; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER verifica_indisponibilita_prenotazione BEFORE INSERT OR UPDATE OF stato ON public.prenotazioni FOR EACH ROW EXECUTE FUNCTION private.verifica_indisponibilita_prenotazione();


--
-- Name: indisponibilita_custodi verifica_periodo_indisponibile; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER verifica_periodo_indisponibile BEFORE INSERT OR UPDATE ON public.indisponibilita_custodi FOR EACH ROW EXECUTE FUNCTION private.verifica_periodo_indisponibile();


--
-- Name: limiti_attivita limiti_attivita_utente_id_fkey; Type: FK CONSTRAINT; Schema: private; Owner: -
--

ALTER TABLE ONLY private.limiti_attivita
    ADD CONSTRAINT limiti_attivita_utente_id_fkey FOREIGN KEY (utente_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: sospensioni_account sospensioni_account_utente_id_fkey; Type: FK CONSTRAINT; Schema: private; Owner: -
--

ALTER TABLE ONLY private.sospensioni_account
    ADD CONSTRAINT sospensioni_account_utente_id_fkey FOREIGN KEY (utente_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: amministratori amministratori_utente_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.amministratori
    ADD CONSTRAINT amministratori_utente_id_fkey FOREIGN KEY (utente_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: annunci_solidali annunci_solidali_autore_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.annunci_solidali
    ADD CONSTRAINT annunci_solidali_autore_id_fkey FOREIGN KEY (autore_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: avatar_utenti avatar_utenti_utente_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.avatar_utenti
    ADD CONSTRAINT avatar_utenti_utente_id_fkey FOREIGN KEY (utente_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: commenti_solidali commenti_solidali_annuncio_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.commenti_solidali
    ADD CONSTRAINT commenti_solidali_annuncio_id_fkey FOREIGN KEY (annuncio_id) REFERENCES public.annunci_solidali(id) ON DELETE CASCADE;


--
-- Name: commenti_solidali commenti_solidali_autore_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.commenti_solidali
    ADD CONSTRAINT commenti_solidali_autore_id_fkey FOREIGN KEY (autore_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: eventi_prenotazione eventi_prenotazione_prenotazione_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.eventi_prenotazione
    ADD CONSTRAINT eventi_prenotazione_prenotazione_id_fkey FOREIGN KEY (prenotazione_id) REFERENCES public.prenotazioni(id);


--
-- Name: indisponibilita_custodi indisponibilita_custodi_custode_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.indisponibilita_custodi
    ADD CONSTRAINT indisponibilita_custodi_custode_id_fkey FOREIGN KEY (custode_id) REFERENCES public.profili_custodi(id) ON DELETE CASCADE;


--
-- Name: messaggi messaggi_destinatario_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.messaggi
    ADD CONSTRAINT messaggi_destinatario_id_fkey FOREIGN KEY (destinatario_id) REFERENCES auth.users(id);


--
-- Name: messaggi messaggi_mittente_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.messaggi
    ADD CONSTRAINT messaggi_mittente_id_fkey FOREIGN KEY (mittente_id) REFERENCES auth.users(id);


--
-- Name: moderatori moderatori_utente_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.moderatori
    ADD CONSTRAINT moderatori_utente_id_fkey FOREIGN KEY (utente_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: nomi_chat nomi_chat_utente_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.nomi_chat
    ADD CONSTRAINT nomi_chat_utente_id_fkey FOREIGN KEY (utente_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: notifiche notifiche_annuncio_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notifiche
    ADD CONSTRAINT notifiche_annuncio_id_fkey FOREIGN KEY (annuncio_id) REFERENCES public.annunci_solidali(id) ON DELETE SET NULL;


--
-- Name: prenotazioni prenotazioni_custode_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prenotazioni
    ADD CONSTRAINT prenotazioni_custode_id_fkey FOREIGN KEY (custode_id) REFERENCES auth.users(id);


--
-- Name: prenotazioni_nascoste prenotazioni_nascoste_prenotazione_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prenotazioni_nascoste
    ADD CONSTRAINT prenotazioni_nascoste_prenotazione_id_fkey FOREIGN KEY (prenotazione_id) REFERENCES public.prenotazioni(id) ON DELETE CASCADE;


--
-- Name: prenotazioni_nascoste prenotazioni_nascoste_utente_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prenotazioni_nascoste
    ADD CONSTRAINT prenotazioni_nascoste_utente_id_fkey FOREIGN KEY (utente_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: prenotazioni prenotazioni_proprietario_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prenotazioni
    ADD CONSTRAINT prenotazioni_proprietario_id_fkey FOREIGN KEY (proprietario_id) REFERENCES auth.users(id);


--
-- Name: recensioni recensioni_prenotazione_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.recensioni
    ADD CONSTRAINT recensioni_prenotazione_id_fkey FOREIGN KEY (prenotazione_id) REFERENCES public.prenotazioni(id);


--
-- Name: richieste_assistenza richieste_assistenza_prenotazione_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.richieste_assistenza
    ADD CONSTRAINT richieste_assistenza_prenotazione_id_fkey FOREIGN KEY (prenotazione_id) REFERENCES public.prenotazioni(id);


--
-- Name: richieste_assistenza richieste_assistenza_utente_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.richieste_assistenza
    ADD CONSTRAINT richieste_assistenza_utente_id_fkey FOREIGN KEY (utente_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: segnalazioni segnalazioni_autore_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.segnalazioni
    ADD CONSTRAINT segnalazioni_autore_id_fkey FOREIGN KEY (autore_id) REFERENCES auth.users(id);


--
-- Name: segnalazioni segnalazioni_segnalato_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.segnalazioni
    ADD CONSTRAINT segnalazioni_segnalato_id_fkey FOREIGN KEY (segnalato_id) REFERENCES auth.users(id);


--
-- Name: segnalazioni_solidali segnalazioni_solidali_annuncio_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.segnalazioni_solidali
    ADD CONSTRAINT segnalazioni_solidali_annuncio_id_fkey FOREIGN KEY (annuncio_id) REFERENCES public.annunci_solidali(id) ON DELETE CASCADE;


--
-- Name: segnalazioni_solidali segnalazioni_solidali_commento_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.segnalazioni_solidali
    ADD CONSTRAINT segnalazioni_solidali_commento_id_fkey FOREIGN KEY (commento_id) REFERENCES public.commenti_solidali(id) ON DELETE CASCADE;


--
-- Name: segnalazioni_solidali segnalazioni_solidali_segnalante_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.segnalazioni_solidali
    ADD CONSTRAINT segnalazioni_solidali_segnalante_id_fkey FOREIGN KEY (segnalante_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: comuni_italiani; Type: ROW SECURITY; Schema: private; Owner: -
--

ALTER TABLE private.comuni_italiani ENABLE ROW LEVEL SECURITY;

--
-- Name: comuni_italiani comuni_solidale_lettura; Type: POLICY; Schema: private; Owner: -
--

CREATE POLICY comuni_solidale_lettura ON private.comuni_italiani FOR SELECT TO authenticated USING (true);


--
-- Name: limiti_attivita; Type: ROW SECURITY; Schema: private; Owner: -
--

ALTER TABLE private.limiti_attivita ENABLE ROW LEVEL SECURITY;

--
-- Name: registro_sospensioni; Type: ROW SECURITY; Schema: private; Owner: -
--

ALTER TABLE private.registro_sospensioni ENABLE ROW LEVEL SECURITY;

--
-- Name: sospensioni_account; Type: ROW SECURITY; Schema: private; Owner: -
--

ALTER TABLE private.sospensioni_account ENABLE ROW LEVEL SECURITY;

--
-- Name: storico_interventi; Type: ROW SECURITY; Schema: private; Owner: -
--

ALTER TABLE private.storico_interventi ENABLE ROW LEVEL SECURITY;

--
-- Name: profili Enable users to view their own data only; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Enable users to view their own data only" ON public.profili FOR SELECT TO authenticated USING ((( SELECT auth.uid() AS uid) = id));


--
-- Name: prenotazioni Gestisci stato prenotazione; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Gestisci stato prenotazione" ON public.prenotazioni FOR UPDATE TO authenticated USING (((proprietario_id = ( SELECT auth.uid() AS uid)) OR (custode_id = ( SELECT auth.uid() AS uid)))) WITH CHECK (((proprietario_id = ( SELECT auth.uid() AS uid)) OR (custode_id = ( SELECT auth.uid() AS uid))));


--
-- Name: messaggi Invia messaggi; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Invia messaggi" ON public.messaggi FOR INSERT TO authenticated WITH CHECK ((mittente_id = ( SELECT auth.uid() AS uid)));


--
-- Name: prenotazioni Leggi le tue prenotazioni; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Leggi le tue prenotazioni" ON public.prenotazioni FOR SELECT TO authenticated USING (((proprietario_id = ( SELECT auth.uid() AS uid)) OR (custode_id = ( SELECT auth.uid() AS uid))));


--
-- Name: messaggi Leggi messaggi privati; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Leggi messaggi privati" ON public.messaggi FOR SELECT TO authenticated USING (((mittente_id = ( SELECT auth.uid() AS uid)) OR (destinatario_id = ( SELECT auth.uid() AS uid))));


--
-- Name: prenotazioni Richiedi una prenotazione; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Richiedi una prenotazione" ON public.prenotazioni FOR INSERT TO authenticated WITH CHECK (((proprietario_id = ( SELECT auth.uid() AS uid)) AND (stato = 'in_attesa'::text) AND (EXISTS ( SELECT 1
   FROM public.animali a
  WHERE ((a.id = prenotazioni.animale_id) AND (a.proprietario_id = prenotazioni.proprietario_id)))) AND (EXISTS ( SELECT 1
   FROM public.custodi_ricerca c
  WHERE (c.id = prenotazioni.custode_id))) AND (data_inizio >= ((now() AT TIME ZONE 'Europe/Rome'::text))::date)));


--
-- Name: nomi_chat Utenti autenticati leggono nomi chat; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Utenti autenticati leggono nomi chat" ON public.nomi_chat FOR SELECT TO authenticated USING (true);


--
-- Name: annunci_solidali admin_annunci_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY admin_annunci_read ON public.annunci_solidali FOR SELECT TO authenticated USING ((EXISTS ( SELECT 1
   FROM public.amministratori
  WHERE (amministratori.utente_id = ( SELECT auth.uid() AS uid)))));


--
-- Name: annunci_solidali admin_annunci_review; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY admin_annunci_review ON public.annunci_solidali FOR UPDATE TO authenticated USING (((stato = 'in_revisione'::text) AND (EXISTS ( SELECT 1
   FROM public.amministratori
  WHERE (amministratori.utente_id = ( SELECT auth.uid() AS uid)))))) WITH CHECK (((stato = ANY (ARRAY['pubblicato'::text, 'rifiutato'::text])) AND (EXISTS ( SELECT 1
   FROM public.amministratori
  WHERE (amministratori.utente_id = ( SELECT auth.uid() AS uid))))));


--
-- Name: profili admin_profili; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY admin_profili ON public.profili FOR SELECT TO authenticated USING ((EXISTS ( SELECT 1
   FROM public.amministratori a
  WHERE ((a.utente_id = ( SELECT auth.uid() AS uid)) AND (a.ruolo = ANY (ARRAY['fondatore'::text, 'amministratore'::text]))))));


--
-- Name: amministratori admin_self; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY admin_self ON public.amministratori FOR SELECT TO authenticated USING ((utente_id = ( SELECT auth.uid() AS uid)));


--
-- Name: amministratori; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.amministratori ENABLE ROW LEVEL SECURITY;

--
-- Name: animali; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.animali ENABLE ROW LEVEL SECURITY;

--
-- Name: animali animali_delete_proprietario; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY animali_delete_proprietario ON public.animali FOR DELETE USING ((( SELECT auth.uid() AS uid) = proprietario_id));


--
-- Name: animali animali_insert_proprietario; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY animali_insert_proprietario ON public.animali FOR INSERT WITH CHECK ((( SELECT auth.uid() AS uid) = proprietario_id));


--
-- Name: animali animali_select_proprietario; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY animali_select_proprietario ON public.animali FOR SELECT USING ((( SELECT auth.uid() AS uid) = proprietario_id));


--
-- Name: animali animali_update_proprietario; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY animali_update_proprietario ON public.animali FOR UPDATE USING ((( SELECT auth.uid() AS uid) = proprietario_id)) WITH CHECK ((( SELECT auth.uid() AS uid) = proprietario_id));


--
-- Name: annunci_solidali; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.annunci_solidali ENABLE ROW LEVEL SECURITY;

--
-- Name: richieste_assistenza assistenza_crea; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY assistenza_crea ON public.richieste_assistenza FOR INSERT TO authenticated WITH CHECK (((utente_id = ( SELECT auth.uid() AS uid)) AND (stato = 'aperta'::text) AND (risposta IS NULL)));


--
-- Name: richieste_assistenza assistenza_gestisci; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY assistenza_gestisci ON public.richieste_assistenza FOR UPDATE TO authenticated USING ((EXISTS ( SELECT 1
   FROM public.amministratori a
  WHERE ((a.utente_id = ( SELECT auth.uid() AS uid)) AND (a.ruolo = 'fondatore'::text))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM public.amministratori a
  WHERE ((a.utente_id = ( SELECT auth.uid() AS uid)) AND (a.ruolo = 'fondatore'::text)))));


--
-- Name: richieste_assistenza assistenza_leggi; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY assistenza_leggi ON public.richieste_assistenza FOR SELECT TO authenticated USING (((utente_id = ( SELECT auth.uid() AS uid)) OR (EXISTS ( SELECT 1
   FROM public.amministratori a
  WHERE ((a.utente_id = ( SELECT auth.uid() AS uid)) AND (a.ruolo = 'fondatore'::text))))));


--
-- Name: avatar_utenti avatar_inserimento; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY avatar_inserimento ON public.avatar_utenti FOR INSERT TO authenticated WITH CHECK ((utente_id = ( SELECT auth.uid() AS uid)));


--
-- Name: avatar_utenti avatar_lettura; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY avatar_lettura ON public.avatar_utenti FOR SELECT TO authenticated USING (true);


--
-- Name: avatar_utenti avatar_modifica; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY avatar_modifica ON public.avatar_utenti FOR UPDATE TO authenticated USING ((utente_id = ( SELECT auth.uid() AS uid))) WITH CHECK ((utente_id = ( SELECT auth.uid() AS uid)));


--
-- Name: avatar_utenti; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.avatar_utenti ENABLE ROW LEVEL SECURITY;

--
-- Name: commenti_solidali commenti_crea; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY commenti_crea ON public.commenti_solidali FOR INSERT TO authenticated WITH CHECK (((autore_id = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM public.annunci_solidali a
  WHERE ((a.id = commenti_solidali.annuncio_id) AND (a.stato = 'pubblicato'::text))))));


--
-- Name: commenti_solidali commenti_elimina; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY commenti_elimina ON public.commenti_solidali FOR DELETE TO authenticated USING ((autore_id = ( SELECT auth.uid() AS uid)));


--
-- Name: commenti_solidali commenti_leggi; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY commenti_leggi ON public.commenti_solidali FOR SELECT TO authenticated USING ((((NOT nascosto) AND (EXISTS ( SELECT 1
   FROM public.annunci_solidali a
  WHERE ((a.id = commenti_solidali.annuncio_id) AND (a.stato = 'pubblicato'::text))))) OR (EXISTS ( SELECT 1
   FROM public.amministratori
  WHERE (amministratori.utente_id = ( SELECT auth.uid() AS uid))))));


--
-- Name: commenti_solidali; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.commenti_solidali ENABLE ROW LEVEL SECURITY;

--
-- Name: profili_custodi custode inserisce il propio profilo; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "custode inserisce il propio profilo" ON public.profili_custodi FOR INSERT TO authenticated WITH CHECK ((( SELECT auth.uid() AS uid) = id));


--
-- Name: profili_custodi custode legge il propio profilo; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "custode legge il propio profilo" ON public.profili_custodi FOR SELECT TO authenticated USING ((( SELECT auth.uid() AS uid) = id));


--
-- Name: profili_custodi custode modifica il propio profilo; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "custode modifica il propio profilo" ON public.profili_custodi FOR UPDATE TO authenticated USING ((( SELECT auth.uid() AS uid) = id)) WITH CHECK ((( SELECT auth.uid() AS uid) = id));


--
-- Name: profili_custodi custodi_ricerca_autenticati; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY custodi_ricerca_autenticati ON public.profili_custodi FOR SELECT TO authenticated USING ((( SELECT auth.uid() AS uid) IS NOT NULL));


--
-- Name: indisponibilita_custodi elimina_proprie; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY elimina_proprie ON public.indisponibilita_custodi FOR DELETE TO authenticated USING ((custode_id = ( SELECT auth.uid() AS uid)));


--
-- Name: eventi_prenotazione eventi_parti; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY eventi_parti ON public.eventi_prenotazione FOR SELECT TO authenticated USING ((EXISTS ( SELECT 1
   FROM public.prenotazioni p
  WHERE ((p.id = eventi_prenotazione.prenotazione_id) AND ((p.proprietario_id = ( SELECT auth.uid() AS uid)) OR (p.custode_id = ( SELECT auth.uid() AS uid)))))));


--
-- Name: eventi_prenotazione; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.eventi_prenotazione ENABLE ROW LEVEL SECURITY;

--
-- Name: indisponibilita_custodi; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.indisponibilita_custodi ENABLE ROW LEVEL SECURITY;

--
-- Name: indisponibilita_custodi inserisci_proprie; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY inserisci_proprie ON public.indisponibilita_custodi FOR INSERT TO authenticated WITH CHECK ((custode_id = ( SELECT auth.uid() AS uid)));


--
-- Name: segnalazioni invia_segnalazione; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY invia_segnalazione ON public.segnalazioni FOR INSERT TO authenticated WITH CHECK (((autore_id = ( SELECT auth.uid() AS uid)) AND (stato = 'nuova'::text)));


--
-- Name: prenotazioni_nascoste leggi_nascoste; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY leggi_nascoste ON public.prenotazioni_nascoste FOR SELECT TO authenticated USING ((utente_id = ( SELECT auth.uid() AS uid)));


--
-- Name: indisponibilita_custodi leggi_proprie; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY leggi_proprie ON public.indisponibilita_custodi FOR SELECT TO authenticated USING ((custode_id = ( SELECT auth.uid() AS uid)));


--
-- Name: moderatori leggi_ruolo_proprio; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY leggi_ruolo_proprio ON public.moderatori FOR SELECT TO authenticated USING ((utente_id = ( SELECT auth.uid() AS uid)));


--
-- Name: messaggi; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.messaggi ENABLE ROW LEVEL SECURITY;

--
-- Name: moderatori; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.moderatori ENABLE ROW LEVEL SECURITY;

--
-- Name: segnalazioni moderatori_aggiornano; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY moderatori_aggiornano ON public.segnalazioni FOR UPDATE TO authenticated USING ((EXISTS ( SELECT 1
   FROM public.amministratori
  WHERE (amministratori.utente_id = ( SELECT auth.uid() AS uid))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM public.amministratori
  WHERE (amministratori.utente_id = ( SELECT auth.uid() AS uid)))));


--
-- Name: segnalazioni moderatori_leggono; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY moderatori_leggono ON public.segnalazioni FOR SELECT TO authenticated USING ((EXISTS ( SELECT 1
   FROM public.amministratori
  WHERE (amministratori.utente_id = ( SELECT auth.uid() AS uid)))));


--
-- Name: prenotazioni_nascoste nascondi_scadute; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY nascondi_scadute ON public.prenotazioni_nascoste FOR INSERT TO authenticated WITH CHECK (((utente_id = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM public.prenotazioni p
  WHERE ((p.id = prenotazioni_nascoste.prenotazione_id) AND ((p.proprietario_id = ( SELECT auth.uid() AS uid)) OR (p.custode_id = ( SELECT auth.uid() AS uid))) AND (p.stato = ANY (ARRAY['rifiutata'::text, 'annullata'::text])) AND (p.data_fine < ((now() AT TIME ZONE 'Europe/Rome'::text))::date))))));


--
-- Name: nomi_chat; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.nomi_chat ENABLE ROW LEVEL SECURITY;

--
-- Name: notifiche; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.notifiche ENABLE ROW LEVEL SECURITY;

--
-- Name: prenotazioni; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.prenotazioni ENABLE ROW LEVEL SECURITY;

--
-- Name: prenotazioni_nascoste; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.prenotazioni_nascoste ENABLE ROW LEVEL SECURITY;

--
-- Name: profili; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.profili ENABLE ROW LEVEL SECURITY;

--
-- Name: profili_custodi; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.profili_custodi ENABLE ROW LEVEL SECURITY;

--
-- Name: recensioni recensione_verificata; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY recensione_verificata ON public.recensioni FOR INSERT TO authenticated WITH CHECK (((proprietario_id = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM public.prenotazioni p
  WHERE ((p.id = recensioni.prenotazione_id) AND (p.proprietario_id = recensioni.proprietario_id) AND (p.custode_id = recensioni.custode_id) AND (p.stato = 'completata'::text) AND (p.data_fine < ((now() AT TIME ZONE 'Europe/Rome'::text))::date))))));


--
-- Name: recensioni; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.recensioni ENABLE ROW LEVEL SECURITY;

--
-- Name: recensioni recensioni_proprie; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY recensioni_proprie ON public.recensioni FOR SELECT TO authenticated USING (((proprietario_id = ( SELECT auth.uid() AS uid)) OR (custode_id = ( SELECT auth.uid() AS uid))));


--
-- Name: registro_moderazione; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.registro_moderazione ENABLE ROW LEVEL SECURITY;

--
-- Name: registro_ruoli; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.registro_ruoli ENABLE ROW LEVEL SECURITY;

--
-- Name: richieste_assistenza; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.richieste_assistenza ENABLE ROW LEVEL SECURITY;

--
-- Name: prenotazioni_nascoste ripristina_nascoste; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY ripristina_nascoste ON public.prenotazioni_nascoste FOR DELETE TO authenticated USING ((utente_id = ( SELECT auth.uid() AS uid)));


--
-- Name: segnalazioni; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.segnalazioni ENABLE ROW LEVEL SECURITY;

--
-- Name: segnalazioni_solidali segnalazioni_admin; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY segnalazioni_admin ON public.segnalazioni_solidali FOR SELECT TO authenticated USING ((EXISTS ( SELECT 1
   FROM public.amministratori
  WHERE (amministratori.utente_id = ( SELECT auth.uid() AS uid)))));


--
-- Name: segnalazioni_solidali segnalazioni_crea; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY segnalazioni_crea ON public.segnalazioni_solidali FOR INSERT TO authenticated WITH CHECK (((segnalante_id = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM public.annunci_solidali a
  WHERE ((a.id = segnalazioni_solidali.annuncio_id) AND (a.stato = 'pubblicato'::text)))) AND ((commento_id IS NULL) OR (EXISTS ( SELECT 1
   FROM public.commenti_solidali c
  WHERE ((c.id = segnalazioni_solidali.commento_id) AND (c.annuncio_id = segnalazioni_solidali.annuncio_id)))))));


--
-- Name: segnalazioni_solidali; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.segnalazioni_solidali ENABLE ROW LEVEL SECURITY;

--
-- Name: annunci_solidali solidali_chiudi; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY solidali_chiudi ON public.annunci_solidali FOR UPDATE TO authenticated USING (((autore_id = ( SELECT auth.uid() AS uid)) AND (stato = ANY (ARRAY['in_revisione'::text, 'pubblicato'::text])))) WITH CHECK (((autore_id = ( SELECT auth.uid() AS uid)) AND (stato = 'risolto'::text)));


--
-- Name: annunci_solidali solidali_crea; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY solidali_crea ON public.annunci_solidali FOR INSERT TO authenticated WITH CHECK (((autore_id = ( SELECT auth.uid() AS uid)) AND (stato = 'in_revisione'::text)));


--
-- Name: annunci_solidali solidali_leggi; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY solidali_leggi ON public.annunci_solidali FOR SELECT TO authenticated USING (((stato = 'pubblicato'::text) OR (autore_id = ( SELECT auth.uid() AS uid))));


--
-- Name: profili utenti possono creare il propio profilo; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "utenti possono creare il propio profilo" ON public.profili FOR INSERT TO authenticated WITH CHECK ((( SELECT auth.uid() AS uid) = id));


--
-- Name: profili utenti possono modificare il propio profilo; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "utenti possono modificare il propio profilo" ON public.profili FOR UPDATE TO authenticated USING ((( SELECT auth.uid() AS uid) = id)) WITH CHECK ((( SELECT auth.uid() AS uid) = id));


--
-- Name: notifiche utenti_aggiornano_proprie_notifiche; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY utenti_aggiornano_proprie_notifiche ON public.notifiche FOR UPDATE USING ((( SELECT auth.uid() AS uid) = utente_id)) WITH CHECK ((( SELECT auth.uid() AS uid) = utente_id));


--
-- Name: notifiche utenti_eliminano_proprie_notifiche_lette; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY utenti_eliminano_proprie_notifiche_lette ON public.notifiche FOR DELETE TO authenticated USING (((( SELECT auth.uid() AS uid) = utente_id) AND (letta IS TRUE)));


--
-- Name: notifiche utenti_leggono_proprie_notifiche; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY utenti_leggono_proprie_notifiche ON public.notifiche FOR SELECT USING ((( SELECT auth.uid() AS uid) = utente_id));


--
-- Name: supabase_realtime notifiche; Type: PUBLICATION TABLE; Schema: public; Owner: -
--

ALTER PUBLICATION supabase_realtime ADD TABLE ONLY public.notifiche;


--
-- PostgreSQL database dump complete
--



-- 20261205190904 ripristino_configurazione_storage_e_rpc_verificate
SET LOCAL search_path TO public;
INSERT INTO storage.buckets (id,name,public,file_size_limit,allowed_mime_types) VALUES ('avatar-utenti','avatar-utenti',false,5242880,ARRAY['image/jpeg','image/png','image/webp']),
('foto-animali','foto-animali',false,5242880,ARRAY['image/jpeg','image/png','image/webp']),
('foto-custodi','foto-custodi',false,5242880,ARRAY['image/jpeg','image/png','image/webp']),
('foto-solidali','foto-solidali',false,5242880,ARRAY['image/jpeg','image/png','image/webp']);
CREATE POLICY "Aggiornamento foto proprietario 1ba22as_0" ON storage.objects AS PERMISSIVE FOR UPDATE TO authenticated USING (((bucket_id = 'foto-animali'::text) AND ((storage.foldername(name))[1] = (auth.uid())::text))) WITH CHECK (((bucket_id = 'foto-animali'::text) AND ((storage.foldername(name))[1] = (( SELECT auth.uid() AS uid))::text)));
CREATE POLICY "Aggiornamento foto proprietario 1ba22as_1" ON storage.objects AS PERMISSIVE FOR SELECT TO authenticated USING (((bucket_id = 'foto-animali'::text) AND ((storage.foldername(name))[1] = (auth.uid())::text)));
CREATE POLICY "Caricamento foto proprietario 1ba22as_0" ON storage.objects AS PERMISSIVE FOR INSERT TO authenticated WITH CHECK (((bucket_id = 'foto-animali'::text) AND ((storage.foldername(name))[1] = (auth.uid())::text)));
CREATE POLICY "Eliminazione foto proprietario 1ba22as_0" ON storage.objects AS PERMISSIVE FOR DELETE TO authenticated USING (((bucket_id = 'foto-animali'::text) AND ((storage.foldername(name))[1] = (auth.uid())::text)));
CREATE POLICY "Eliminazione foto proprietario 1ba22as_1" ON storage.objects AS PERMISSIVE FOR SELECT TO authenticated USING (((bucket_id = 'foto-animali'::text) AND ((storage.foldername(name))[1] = (auth.uid())::text)));
CREATE POLICY "Visualizzazione foto proprietario 1ba22as_0" ON storage.objects AS PERMISSIVE FOR SELECT TO authenticated USING (((bucket_id = 'foto-animali'::text) AND ((storage.foldername(name))[1] = (auth.uid())::text)));
CREATE POLICY admin_foto_review ON storage.objects AS PERMISSIVE FOR SELECT TO authenticated USING (((bucket_id = 'foto-solidali'::text) AND (EXISTS ( SELECT 1
   FROM amministratori
  WHERE (amministratori.utente_id = ( SELECT auth.uid() AS uid))))));
CREATE POLICY avatar_foto_elimina ON storage.objects AS PERMISSIVE FOR DELETE TO authenticated USING (((bucket_id = 'avatar-utenti'::text) AND (name = ((( SELECT auth.uid() AS uid))::text || '/profilo'::text))));
CREATE POLICY avatar_foto_inserimento ON storage.objects AS PERMISSIVE FOR INSERT TO authenticated WITH CHECK (((bucket_id = 'avatar-utenti'::text) AND (name = ((( SELECT auth.uid() AS uid))::text || '/profilo'::text))));
CREATE POLICY avatar_foto_lettura ON storage.objects AS PERMISSIVE FOR SELECT TO authenticated USING ((bucket_id = 'avatar-utenti'::text));
CREATE POLICY avatar_foto_modifica ON storage.objects AS PERMISSIVE FOR UPDATE TO authenticated USING (((bucket_id = 'avatar-utenti'::text) AND (name = ((( SELECT auth.uid() AS uid))::text || '/profilo'::text)))) WITH CHECK (((bucket_id = 'avatar-utenti'::text) AND (name = ((( SELECT auth.uid() AS uid))::text || '/profilo'::text))));
CREATE POLICY foto_custodi_elimina ON storage.objects AS PERMISSIVE FOR DELETE TO authenticated USING (((bucket_id = 'foto-custodi'::text) AND (name = ((( SELECT auth.uid() AS uid))::text || '/profilo'::text))));
CREATE POLICY foto_custodi_inserimento ON storage.objects AS PERMISSIVE FOR INSERT TO authenticated WITH CHECK (((bucket_id = 'foto-custodi'::text) AND (name = ((( SELECT auth.uid() AS uid))::text || '/profilo'::text))));
CREATE POLICY foto_custodi_lettura ON storage.objects AS PERMISSIVE FOR SELECT TO authenticated USING ((bucket_id = 'foto-custodi'::text));
CREATE POLICY foto_custodi_modifica ON storage.objects AS PERMISSIVE FOR UPDATE TO authenticated USING (((bucket_id = 'foto-custodi'::text) AND (name = ((( SELECT auth.uid() AS uid))::text || '/profilo'::text)))) WITH CHECK (((bucket_id = 'foto-custodi'::text) AND (name = ((( SELECT auth.uid() AS uid))::text || '/profilo'::text))));
CREATE POLICY solidali_foto_crea ON storage.objects AS PERMISSIVE FOR INSERT TO authenticated WITH CHECK (((bucket_id = 'foto-solidali'::text) AND (EXISTS ( SELECT 1
   FROM annunci_solidali a
  WHERE ((objects.name = (((a.autore_id)::text || '/'::text) || (a.id)::text)) AND (a.autore_id = ( SELECT auth.uid() AS uid)) AND (a.stato = 'in_revisione'::text) AND a.foto)))));
CREATE POLICY solidali_foto_leggi ON storage.objects AS PERMISSIVE FOR SELECT TO authenticated USING (((bucket_id = 'foto-solidali'::text) AND (EXISTS ( SELECT 1
   FROM annunci_solidali a
  WHERE ((objects.name = (((a.autore_id)::text || '/'::text) || (a.id)::text)) AND ((a.stato = 'pubblicato'::text) OR (a.autore_id = ( SELECT auth.uid() AS uid))))))));
CREATE POLICY sospensione_storage_insert ON storage.objects AS RESTRICTIVE FOR INSERT TO authenticated WITH CHECK (((bucket_id <> ALL (ARRAY['foto-animali'::text, 'foto-custodi'::text, 'avatar-utenti'::text, 'foto-solidali'::text])) OR (NOT ( SELECT private.account_sospeso(auth.uid()) AS account_sospeso))));
CREATE POLICY sospensione_storage_update ON storage.objects AS RESTRICTIVE FOR UPDATE TO authenticated USING (((bucket_id <> ALL (ARRAY['foto-animali'::text, 'foto-custodi'::text, 'avatar-utenti'::text, 'foto-solidali'::text])) OR (NOT ( SELECT private.account_sospeso(auth.uid()) AS account_sospeso)))) WITH CHECK (((bucket_id <> ALL (ARRAY['foto-animali'::text, 'foto-custodi'::text, 'avatar-utenti'::text, 'foto-solidali'::text])) OR (NOT ( SELECT private.account_sospeso(auth.uid()) AS account_sospeso))));
GRANT EXECUTE ON FUNCTION public.cerca_custodi_disponibili(p_comune text, p_inizio date, p_fine date) TO authenticated;
GRANT EXECUTE ON FUNCTION public.dettagli_prenotazioni_inviate() TO authenticated;
GRANT EXECUTE ON FUNCTION public.dettagli_prenotazioni_ricevute() TO authenticated;
GRANT EXECUTE ON FUNCTION public.elenco_collaboratori() TO authenticated;
GRANT EXECUTE ON FUNCTION public.gestisci_collaboratore(p_email text, p_ruolo text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.nascondi_annuncio(p_id uuid, p_nota text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.nascondi_commento(p_id uuid, p_nota text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.revisiona_segnalazione(p_id uuid, p_esito text, p_nota text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.valutazioni_custodi(p_ids uuid[]) TO authenticated;
GRANT EXECUTE ON FUNCTION public.verifica_dati_assistenza(p_richiesta uuid) TO authenticated;

-- 20261205191013 allinea_rpc_restanti_al_database_originale
CREATE OR REPLACE FUNCTION public.gestisci_sospensione(p_id uuid, p_attiva boolean, p_motivo text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
$function$
;
GRANT EXECUTE ON FUNCTION public.gestisci_sospensione(p_id uuid, p_attiva boolean, p_motivo text) TO authenticated;
CREATE OR REPLACE FUNCTION public.risolvi_custodia_non_svolta(p_richiesta uuid, p_motivo text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end; $function$
;
GRANT EXECUTE ON FUNCTION public.risolvi_custodia_non_svolta(p_richiesta uuid, p_motivo text) TO authenticated;
CREATE OR REPLACE FUNCTION public.risorse_piattaforma()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
 if auth.uid() is null or not exists(select 1 from public.amministratori where utente_id=auth.uid() and ruolo='fondatore') then raise exception 'Accesso negato' using errcode='42501'; end if;
 return jsonb_build_object(
 'database_bytes',pg_catalog.pg_database_size(pg_catalog.current_database()),
 'storage_bytes',(select coalesce(sum(case when metadata->>'size' ~ '^[0-9]+$' then (metadata->>'size')::bigint else 0 end),0) from storage.objects),
 'oggetti',(select count(*) from storage.objects),
 'account',(select count(*) from auth.users),
 'oggetti_senza_misura',(select count(*) from storage.objects where not coalesce(metadata->>'size' ~ '^[0-9]+$',false)),
 'rilevato_il',statement_timestamp());
end; $function$
;
GRANT EXECUTE ON FUNCTION public.risorse_piattaforma() TO authenticated;
CREATE OR REPLACE FUNCTION public.stato_sospensioni(p_ids uuid[])
 RETURNS TABLE(utente_id uuid, attiva boolean, motivo text, modificata_il timestamp with time zone)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
 if not exists(select 1 from public.amministratori a where a.utente_id=auth.uid() and a.ruolo='fondatore') then raise exception 'Accesso negato' using errcode='42501'; end if;
 if coalesce(cardinality(p_ids),0)>100 then raise exception 'Troppi account'; end if;
 return query select s.utente_id,s.attiva,s.motivo,s.modificata_il from private.sospensioni_account s where s.utente_id=any(p_ids);
end;
$function$
;
GRANT EXECUTE ON FUNCTION public.stato_sospensioni(p_ids uuid[]) TO authenticated;
CREATE OR REPLACE FUNCTION public.storico_interventi_admin(p_prima_di bigint DEFAULT NULL::bigint)
 RETURNS TABLE(id bigint, attore uuid, ruolo text, area text, elemento_id uuid, prima text, dopo text, avvenuto_il timestamp with time zone)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
 if not exists(select 1 from public.amministratori a where a.utente_id=auth.uid() and a.ruolo='fondatore') then raise exception 'Accesso negato' using errcode='42501'; end if;
 return query select s.id,s.attore,s.ruolo,s.area,s.elemento_id,s.prima,s.dopo,s.avvenuto_il
 from private.storico_interventi s where p_prima_di is null or s.id<p_prima_di order by s.id desc limit 30;
end; $function$
;
GRANT EXECUTE ON FUNCTION public.storico_interventi_admin(p_prima_di bigint) TO authenticated;

-- 20261205191056 ripristino_grant_tabelle_authenticated
GRANT SELECT ON TABLE private.comuni_italiani TO authenticated;
GRANT SELECT ON TABLE public.amministratori TO authenticated;
GRANT DELETE ON TABLE public.animali TO authenticated;
GRANT INSERT ON TABLE public.animali TO authenticated;
GRANT REFERENCES ON TABLE public.animali TO authenticated;
GRANT SELECT ON TABLE public.animali TO authenticated;
GRANT TRIGGER ON TABLE public.animali TO authenticated;
GRANT TRUNCATE ON TABLE public.animali TO authenticated;
GRANT UPDATE ON TABLE public.animali TO authenticated;
GRANT SELECT ON TABLE public.annunci_solidali TO authenticated;
GRANT INSERT ON TABLE public.avatar_utenti TO authenticated;
GRANT SELECT ON TABLE public.avatar_utenti TO authenticated;
GRANT UPDATE ON TABLE public.avatar_utenti TO authenticated;
GRANT DELETE ON TABLE public.commenti_solidali TO authenticated;
GRANT SELECT ON TABLE public.commenti_solidali TO authenticated;
GRANT REFERENCES ON TABLE public.custodi_ricerca TO authenticated;
GRANT SELECT ON TABLE public.custodi_ricerca TO authenticated;
GRANT TRIGGER ON TABLE public.custodi_ricerca TO authenticated;
GRANT TRUNCATE ON TABLE public.custodi_ricerca TO authenticated;
GRANT SELECT ON TABLE public.eventi_prenotazione TO authenticated;
GRANT DELETE ON TABLE public.indisponibilita_custodi TO authenticated;
GRANT INSERT ON TABLE public.indisponibilita_custodi TO authenticated;
GRANT SELECT ON TABLE public.indisponibilita_custodi TO authenticated;
GRANT INSERT ON TABLE public.messaggi TO authenticated;
GRANT SELECT ON TABLE public.messaggi TO authenticated;
GRANT SELECT ON TABLE public.moderatori TO authenticated;
GRANT SELECT ON TABLE public.nomi_chat TO authenticated;
GRANT DELETE ON TABLE public.notifiche TO authenticated;
GRANT SELECT ON TABLE public.notifiche TO authenticated;
GRANT INSERT ON TABLE public.prenotazioni TO authenticated;
GRANT SELECT ON TABLE public.prenotazioni TO authenticated;
GRANT DELETE ON TABLE public.prenotazioni_nascoste TO authenticated;
GRANT INSERT ON TABLE public.prenotazioni_nascoste TO authenticated;
GRANT SELECT ON TABLE public.prenotazioni_nascoste TO authenticated;
GRANT INSERT ON TABLE public.profili TO authenticated;
GRANT SELECT ON TABLE public.profili TO authenticated;
GRANT UPDATE ON TABLE public.profili TO authenticated;
GRANT DELETE ON TABLE public.profili_custodi TO authenticated;
GRANT INSERT ON TABLE public.profili_custodi TO authenticated;
GRANT REFERENCES ON TABLE public.profili_custodi TO authenticated;
GRANT SELECT ON TABLE public.profili_custodi TO authenticated;
GRANT TRIGGER ON TABLE public.profili_custodi TO authenticated;
GRANT TRUNCATE ON TABLE public.profili_custodi TO authenticated;
GRANT UPDATE ON TABLE public.profili_custodi TO authenticated;
GRANT INSERT ON TABLE public.recensioni TO authenticated;
GRANT SELECT ON TABLE public.recensioni TO authenticated;
GRANT SELECT ON TABLE public.richieste_assistenza TO authenticated;
GRANT SELECT ON TABLE public.segnalazioni TO authenticated;
GRANT SELECT ON TABLE public.segnalazioni_solidali TO authenticated;

-- 20261205194225 allinea_permesso_account_sospeso
GRANT USAGE ON SCHEMA private TO authenticated; GRANT EXECUTE ON FUNCTION private.account_sospeso(uuid) TO authenticated;

-- 20261205194854 revoca_truncate_trigger_animali_profili_custodi
REVOKE TRUNCATE, TRIGGER ON TABLE public.animali, public.profili_custodi FROM authenticated;

-- 20261205195308 allinea_grant_convalida_comune
GRANT EXECUTE ON FUNCTION private.convalida_comune_italiano(), private.risolvi_comune_solidale(text) TO authenticated;

-- 20261205201513 allinea_rpc_funzioni_app_nel_collaudo
GRANT EXECUTE ON FUNCTION public.cerca_annunci_solidali(p_categoria text, p_raggio text, p_stato text, p_pagina integer, p_target uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.suggerisci_comuni_italiani(p_testo text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.cerca_custodi_geografici(p_comuni text[], p_raggio integer, p_inizio date, p_fine date, p_pagina integer) TO authenticated;
GRANT EXECUTE ON FUNCTION public.verifica_comune_italiano(p_testo text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.stato_mia_sospensione() TO authenticated;
GRANT EXECUTE ON FUNCTION public.elenco_conversazioni(p_pagina integer) TO authenticated;

-- 20261205201635 allinea_privilegi_colonna_flussi_nel_collaudo
GRANT INSERT (categoria) ON TABLE public.annunci_solidali TO authenticated;
GRANT INSERT (comune) ON TABLE public.annunci_solidali TO authenticated;
GRANT INSERT (descrizione) ON TABLE public.annunci_solidali TO authenticated;
GRANT INSERT (foto) ON TABLE public.annunci_solidali TO authenticated;
GRANT UPDATE (stato) ON TABLE public.annunci_solidali TO authenticated;
GRANT INSERT (titolo) ON TABLE public.annunci_solidali TO authenticated;
GRANT INSERT (annuncio_id) ON TABLE public.commenti_solidali TO authenticated;
GRANT INSERT (testo) ON TABLE public.commenti_solidali TO authenticated;
GRANT UPDATE (letta) ON TABLE public.notifiche TO authenticated;
GRANT UPDATE (stato) ON TABLE public.prenotazioni TO authenticated;
GRANT INSERT (categoria) ON TABLE public.richieste_assistenza TO authenticated;
GRANT INSERT (prenotazione_id) ON TABLE public.richieste_assistenza TO authenticated;
GRANT UPDATE (risposta) ON TABLE public.richieste_assistenza TO authenticated;
GRANT UPDATE (stato) ON TABLE public.richieste_assistenza TO authenticated;
GRANT INSERT (testo) ON TABLE public.richieste_assistenza TO authenticated;
GRANT INSERT (tipo_problema) ON TABLE public.richieste_assistenza TO authenticated;
GRANT INSERT (autore_id) ON TABLE public.segnalazioni TO authenticated;
GRANT INSERT (dettagli) ON TABLE public.segnalazioni TO authenticated;
GRANT INSERT (motivo) ON TABLE public.segnalazioni TO authenticated;
GRANT INSERT (segnalato_id) ON TABLE public.segnalazioni TO authenticated;
GRANT UPDATE (stato) ON TABLE public.segnalazioni TO authenticated;
GRANT INSERT (annuncio_id) ON TABLE public.segnalazioni_solidali TO authenticated;
GRANT INSERT (commento_id) ON TABLE public.segnalazioni_solidali TO authenticated;
GRANT INSERT (motivo) ON TABLE public.segnalazioni_solidali TO authenticated;

-- 20261206164858 angel_account_erasure_guard
-- Apply only to Angel Test Ripristino.
CREATE TABLE private.account_erasure_blocks (
  user_id uuid PRIMARY KEY,
  blocked_at timestamptz NOT NULL DEFAULT now()
);
ALTER TABLE private.account_erasure_blocks ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON private.account_erasure_blocks FROM PUBLIC, anon, authenticated;

CREATE FUNCTION public.angel_erasure_blocked() RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = ''
AS $guard$
  SELECT EXISTS (SELECT 1 FROM private.account_erasure_blocks WHERE user_id = auth.uid())
$guard$;
REVOKE ALL ON FUNCTION public.angel_erasure_blocked() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.angel_erasure_blocked() TO authenticated;

CREATE POLICY angel_erasure_block ON storage.objects AS RESTRICTIVE
FOR ALL TO authenticated
USING (NOT (SELECT public.angel_erasure_blocked()))
WITH CHECK (NOT (SELECT public.angel_erasure_blocked()));

CREATE FUNCTION public.angel_erasure_pre_request() RETURNS void
LANGUAGE plpgsql SET search_path = ''
AS $guard$
BEGIN
  IF current_user = 'authenticated' AND public.angel_erasure_blocked() THEN
    RAISE insufficient_privilege USING MESSAGE = 'Account in chiusura';
  END IF;
END;
$guard$;
REVOKE ALL ON FUNCTION public.angel_erasure_pre_request() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.angel_erasure_pre_request() TO anon, authenticated, service_role;
DO $guard$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname='authenticator' AND EXISTS
    (SELECT 1 FROM unnest(rolconfig) AS cfg WHERE cfg LIKE 'pgrst.db_pre_request=%')) THEN
    RAISE EXCEPTION 'Hook PostgREST esistente da preservare';
  END IF;
END;
$guard$;
ALTER ROLE authenticator SET pgrst.db_pre_request = 'public.angel_erasure_pre_request';
NOTIFY pgrst, 'reload config';
NOTIFY pgrst, 'reload schema';

-- 20261206164932 angel_account_erasure_realtime_notifications
CREATE POLICY angel_erasure_block_realtime_notifications ON public.notifiche AS RESTRICTIVE
FOR SELECT TO authenticated
USING (NOT (SELECT public.angel_erasure_blocked()));

-- 20261206165646 angel_storico_minimo_custodie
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

-- 20261206165944 angel_avvio_chiusura_account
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

-- 20261206173730 ripristina_schema_data_api_pubblico
ALTER ROLE authenticator SET pgrst.db_schemas = 'public';
NOTIFY pgrst, 'reload config';
NOTIFY pgrst, 'reload schema';

-- 20261206193530 profilo_completo_notifica_chat_staging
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

-- 20261206201246 angel_finalizza_chiusura_account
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

-- 20261206202428 angel_richiesta_chiusura_account
-- Angel Test Ripristino only. Requests do not themselves erase data.
CREATE TABLE private.richieste_chiusura_account (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  utente_id uuid NOT NULL UNIQUE,
  ricevuta_il timestamptz NOT NULL DEFAULT now()
);
ALTER TABLE private.richieste_chiusura_account ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON private.richieste_chiusura_account FROM PUBLIC, anon, authenticated;

CREATE FUNCTION public.richiedi_chiusura_account()
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $body$
DECLARE account_id uuid := auth.uid();
DECLARE reference_id uuid;
BEGIN
  IF account_id IS NULL OR NOT EXISTS (SELECT 1 FROM auth.users WHERE id=account_id) THEN
    RAISE insufficient_privilege USING MESSAGE='Accesso richiesto';
  END IF;
  IF public.angel_erasure_blocked() THEN
    RAISE insufficient_privilege USING MESSAGE='Account in chiusura';
  END IF;
  INSERT INTO private.richieste_chiusura_account AS r(utente_id) VALUES(account_id)
    ON CONFLICT (utente_id) DO UPDATE SET utente_id=excluded.utente_id
    RETURNING r.id INTO reference_id;
  RETURN reference_id;
END;
$body$;
REVOKE ALL ON FUNCTION public.richiedi_chiusura_account() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.richiedi_chiusura_account() TO authenticated;
NOTIFY pgrst, 'reload schema';

-- 20261206202931 angel_dipendenze_condivise_chiusura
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
