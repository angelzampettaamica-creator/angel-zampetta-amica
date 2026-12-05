-- Protezione server-side contro approvazioni con foto dichiarata ma assente.
create function private.verifica_foto_annuncio_pubblicato() returns trigger
language plpgsql security definer set search_path to '' as $$
begin
 if new.stato='pubblicato' and old.stato is distinct from new.stato and new.foto
 and not exists(select 1 from storage.objects o where o.bucket_id='foto-solidali'
 and o.name=new.autore_id::text||'/'||new.id::text) then
 raise exception 'Foto non disponibile: impossibile approvare l’annuncio';
 end if;
 return new;
end; $$;
revoke all on function private.verifica_foto_annuncio_pubblicato() from public,anon,authenticated;
create trigger verifica_foto_annuncio_pubblicato before update of stato on public.annunci_solidali
 for each row execute function private.verifica_foto_annuncio_pubblicato();
