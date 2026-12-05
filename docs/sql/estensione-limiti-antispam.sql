-- Estende il limite server-side già esistente, senza nuove tabelle.
create or replace function private.controlla_frequenza()
returns trigger language plpgsql security definer set search_path to '' as $$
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
create trigger limite_prenotazioni before insert on public.prenotazioni for each row execute function private.controlla_frequenza();
create trigger limite_segnalazioni before insert on public.segnalazioni for each row execute function private.controlla_frequenza();
create trigger limite_segnalazioni_solidali before insert on public.segnalazioni_solidali for each row execute function private.controlla_frequenza();
create trigger limite_animali before insert on public.animali for each row execute function private.controlla_frequenza();
