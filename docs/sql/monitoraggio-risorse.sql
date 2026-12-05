-- Monitoraggio aggregato, riservato al fondatore.
create function public.risorse_piattaforma()
returns jsonb language plpgsql stable security definer set search_path to '' as $$
begin
 if auth.uid() is null or not exists(select 1 from public.amministratori where utente_id=auth.uid() and ruolo='fondatore') then raise exception 'Accesso negato' using errcode='42501'; end if;
 return jsonb_build_object(
 'database_bytes',pg_catalog.pg_database_size(pg_catalog.current_database()),
 'storage_bytes',(select coalesce(sum(case when metadata->>'size' ~ '^[0-9]+$' then (metadata->>'size')::bigint else 0 end),0) from storage.objects),
 'oggetti',(select count(*) from storage.objects),
 'account',(select count(*) from auth.users),
 'oggetti_senza_misura',(select count(*) from storage.objects where not coalesce(metadata->>'size' ~ '^[0-9]+$',false)),
 'rilevato_il',statement_timestamp());
end; $$;
revoke all on function public.risorse_piattaforma() from public,anon,authenticated;
grant execute on function public.risorse_piattaforma() to authenticated;
