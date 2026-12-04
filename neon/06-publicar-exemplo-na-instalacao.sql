-- Executar no SQL Editor do Neon, em production / neondb.
-- O livro fica disponível ao público no site e na instalação.
update public.poy_books as b
set visibility = 'public',
    data = jsonb_set(b.data, '{visibility}', '"public"'::jsonb),
    updated_at = clock_timestamp()
from public.poy_accounts as a
join neon_auth."user" as u on u.id::text = a.auth_subject
where b.id = 'poy-exemplo-ines'
  and b.owner_id = a.id
  and lower(u.email) = 'projetodeinteracao@gmail.com'
  and b.visibility <> 'public';

select b.data->>'name' as livro, b.visibility as visibilidade
from public.poy_books as b
join public.poy_accounts as a on a.id = b.owner_id
join neon_auth."user" as u on u.id::text = a.auth_subject
where b.id = 'poy-exemplo-ines'
  and lower(u.email) = 'projetodeinteracao@gmail.com';
