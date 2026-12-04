-- Executar no SQL Editor do Neon, em production / neondb.
begin;

create function pg_temp.corrigir_texto_mapa(registo jsonb)
returns jsonb language sql immutable as $$
  select registo || jsonb_build_object(
    'title', 'O mapa da Inês',
    'text', 'A Inês desenhou-me um mapa para eu chegar a casa dela. Em vez do nome da rua, escreveu: «Vira na casa da vizinha que está sempre à janela.»'
      || E'\n\n' ||
      'Quando cheguei à esquina, a vizinha estava mesmo à janela. Virei ali e encontrei logo a casa da Inês.'
  );
$$;

create function pg_temp.corrigir_pagina_mapa(pagina jsonb)
returns jsonb language sql immutable as $$
  select case when jsonb_typeof(pagina->'elements') = 'array' then
    jsonb_set(pagina, '{elements}', coalesce((
      select jsonb_agg(case when textos.texto is not null then
        jsonb_set(elemento.data, '{text}', to_jsonb(textos.texto))
        else elemento.data end order by elemento.posicao)
      from jsonb_array_elements(pagina->'elements') with ordinality as elemento(data, posicao)
      left join (values
        ('amigos-poy-ines-beatriz-2', 'O mapa da Inês'),
        ('amigos-poy-ines-beatriz-3', 'A Inês desenhou-me um mapa para eu chegar a casa dela. Em vez do nome da rua, escreveu: «Vira na casa da vizinha que está sempre à janela.»'),
        ('amigos-poy-ines-beatriz-4', 'Quando cheguei à esquina, a vizinha estava mesmo à janela. Virei ali e encontrei logo a casa da Inês.'),
        ('amigos-poy-ines-beatriz-5', 'Vira na casa da vizinha que está sempre à janela.')
      ) as textos(id, texto) on textos.id = elemento.data->>'id'
    ), '[]'::jsonb))
    else pagina end;
$$;

create function pg_temp.corrigir_memoria_mapa(memoria jsonb)
returns jsonb language sql immutable as $$
  select case when jsonb_typeof(memoria->'design') = 'object'
    then pg_temp.corrigir_texto_mapa(memoria) ||
      jsonb_build_object('design', pg_temp.corrigir_pagina_mapa(memoria->'design'))
    else pg_temp.corrigir_texto_mapa(memoria) end;
$$;

do $$
declare
  livro public.poy_books%rowtype;
  revisto jsonb;
  pedido_id constant text := 'poy-ines-pedido-beatriz';
  pedidos integer;
begin
  select b.* into livro
  from public.poy_books b
  join public.poy_accounts a on a.id = b.owner_id
  join neon_auth."user" u on u.id::text = a.auth_subject
  where b.id = 'poy-exemplo-ines'
    and lower(u.email) = 'projetodeinteracao@gmail.com'
  for update of b;

  if not found then
    raise exception 'O livro da Inês não foi encontrado na conta dos professores.';
  end if;

  update public.poy_contributions
  set data = pg_temp.corrigir_memoria_mapa(data)
  where id = pedido_id and book_id = livro.id;
  get diagnostics pedidos = row_count;

  revisto := livro.data;
  if jsonb_typeof(revisto->'memories') = 'array' then
    revisto := jsonb_set(revisto, '{memories}', coalesce((
      select jsonb_agg(case when m.data->>'id' = pedido_id
        then pg_temp.corrigir_memoria_mapa(m.data) else m.data end order by m.posicao)
      from jsonb_array_elements(revisto->'memories') with ordinality as m(data, posicao)
    ), '[]'::jsonb));
  end if;

  if jsonb_typeof(revisto->'pages') = 'array' then
    revisto := jsonb_set(revisto, '{pages}', coalesce((
      select jsonb_agg(case when p.data->>'sourceMemoryId' = pedido_id
        or p.data->>'examplePageId' = 'poy-ines-beatriz'
        then pg_temp.corrigir_pagina_mapa(p.data) else p.data end order by p.posicao)
      from jsonb_array_elements(revisto->'pages') with ordinality as p(data, posicao)
    ), '[]'::jsonb));
  end if;

  if revisto is distinct from livro.data then
    update public.poy_books set data = revisto, updated_at = clock_timestamp()
    where id = livro.id;
  elsif pedidos = 0 then
    raise exception 'O pedido da Beatriz não foi encontrado neste exemplar.';
  end if;
end $$;

drop function pg_temp.corrigir_memoria_mapa(jsonb);
drop function pg_temp.corrigir_pagina_mapa(jsonb);
drop function pg_temp.corrigir_texto_mapa(jsonb);

commit;

select status as estado, data->>'title' as titulo, data->>'text' as texto_atual
from public.poy_contributions
where id = 'poy-ines-pedido-beatriz' and book_id = 'poy-exemplo-ines';
