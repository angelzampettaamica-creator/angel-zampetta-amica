-- Paginazione delle conversazioni: una sola anteprima per interlocutore.
create function public.elenco_conversazioni(p_pagina integer default 0)
returns table(interlocutore uuid,mittente_id uuid,testo text,created_at timestamptz)
language sql stable security invoker set search_path to '' as $$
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
revoke all on function public.elenco_conversazioni(integer) from public,anon,authenticated;
grant execute on function public.elenco_conversazioni(integer) to authenticated;
