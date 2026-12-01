-- Executar uma vez numa base vazia no Neon, como proprietário da base.
begin;

-- A futura API assume este papel dentro de cada transa??o.
create role poy_app nologin;
grant poy_app to current_user;
grant usage on schema public to poy_app;

create table public.poy_accounts (
  id uuid primary key default gen_random_uuid(),
  auth_subject text unique
);

-- A configuração da Data API substitui esta função pela identidade do Neon Auth.
create function public.poy_actor_id()
returns uuid language sql stable set search_path = '' as $$
  select nullif(pg_catalog.current_setting('poy.actor_id', true), '')::uuid;
$$;
revoke all on function public.poy_actor_id() from public;
grant execute on function public.poy_actor_id() to poy_app;

create table public.poy_books (
  id text primary key,
  owner_id uuid not null default public.poy_actor_id() references public.poy_accounts(id) on delete cascade,
  visibility text not null check (visibility in ('public', 'private')),
  data jsonb not null check (jsonb_typeof(data) = 'object'),
  updated_at timestamptz not null default now(),
  constraint book_id_matches check (data->>'id' is not null and data->>'id' = id),
  constraint book_owner_matches check (data->>'ownerId' is not null and data->>'ownerId' = owner_id::text),
  constraint book_visibility_matches check (data->>'visibility' is not null and data->>'visibility' = visibility)
);

create table public.poy_contributions (
  id text primary key,
  book_id text not null references public.poy_books(id) on delete cascade,
  sender_id uuid not null default public.poy_actor_id() references public.poy_accounts(id) on delete cascade,
  status text not null default 'pending' check (status in ('pending', 'accepted', 'rejected', 'cancelled')),
  data jsonb not null check (jsonb_typeof(data) = 'object'),
  created_at timestamptz not null default now(),
  constraint contribution_id_matches check (data->>'id' is not null and data->>'id' = id),
  constraint contribution_book_matches check (data->>'bookId' is not null and data->>'bookId' = book_id),
  constraint contribution_sender_matches check (data->>'senderId' is not null and data->>'senderId' = sender_id::text)
);

alter table public.poy_books enable row level security;
alter table public.poy_contributions enable row level security;

grant select on public.poy_books to poy_app;
grant insert, update, delete on public.poy_books to poy_app;
grant select, insert on public.poy_contributions to poy_app;

create policy books_read on public.poy_books for select
  using (visibility = 'public' or owner_id = (select public.poy_actor_id()));
create policy books_create on public.poy_books for insert to poy_app
  with check (owner_id = (select public.poy_actor_id()));
create policy books_edit on public.poy_books for update to poy_app
  using (owner_id = (select public.poy_actor_id())) with check (owner_id = (select public.poy_actor_id()));
create policy books_delete on public.poy_books for delete to poy_app
  using (owner_id = (select public.poy_actor_id()));

create policy contributions_read on public.poy_contributions for select to poy_app
  using (sender_id = (select public.poy_actor_id()) or exists (
    select 1 from public.poy_books b where b.id = book_id and b.owner_id = (select public.poy_actor_id())
  ));
create policy contributions_send on public.poy_contributions for insert to poy_app
  with check (sender_id = (select public.poy_actor_id()) and status = 'pending' and exists (
    select 1 from public.poy_books b where b.id = book_id and b.visibility = 'public'
  ));
-- As decisões e cancelamentos passam por uma função; não há UPDATE direto.
revoke update on public.poy_contributions from poy_app;

create index poy_books_owner_idx on public.poy_books(owner_id);
create index poy_contributions_book_idx on public.poy_contributions(book_id);
create index poy_contributions_sender_idx on public.poy_contributions(sender_id);

-- O responsável decide; o remetente pode cancelar. O bloqueio impede decisões
-- simultâneas e a memória é acrescentada na mesma transação que aceita o pedido.
create or replace function public.poy_decide(p_id text, p_status text)
returns void language plpgsql security definer set search_path = '' as $$
declare
  request public.poy_contributions;
  book public.poy_books;
begin
  if public.poy_actor_id() is null then raise exception 'Inicie sessão.'; end if;
  -- Ordem igual à publicação: livro primeiro, pedido depois, para evitar deadlocks.
  select b.* into book from public.poy_books b
    where b.id = (select c.book_id from public.poy_contributions c where c.id = p_id)
    for update;
  select * into request from public.poy_contributions where id = p_id for update;
  if request.id is null or book.id is null then raise exception 'Pedido não encontrado.'; end if;
  if request.status <> 'pending' then raise exception 'Este pedido já foi tratado. Atualize a página.'; end if;
  if p_status = 'cancelled' then
    if request.sender_id <> public.poy_actor_id() then raise exception 'Sem autorização.'; end if;
  elsif p_status in ('accepted', 'rejected') then
    if book.owner_id <> public.poy_actor_id() then raise exception 'Sem autorização.'; end if;
  else
    raise exception 'Estado inválido.';
  end if;
  if p_status = 'accepted' then
    update public.poy_books set
      data = jsonb_set(data, '{memories}', coalesce(data->'memories', '[]'::jsonb) ||
        jsonb_build_array(request.data || jsonb_build_object('locked', true))),
      updated_at = clock_timestamp()
      where id = book.id;
  end if;
  update public.poy_contributions set status = p_status,
    data = data || jsonb_build_object('status', p_status, 'decidedAt', clock_timestamp())
    where id = p_id;
end;
$$;
revoke all on function public.poy_decide(text, text) from public;
grant execute on function public.poy_decide(text, text) to poy_app;

-- Uma operação da interface corresponde a uma transação: ou tudo é guardado,
-- ou nada é alterado. As tabelas continuam protegidas pelas políticas de RLS.
create or replace function public.poy_commit(p_changes jsonb)
returns void language plpgsql security invoker set search_path = '' as $$
declare
  item jsonb;
  current_book public.poy_books;
  book_data jsonb;
begin
  if public.poy_actor_id() is null then raise exception 'Inicie sessão.'; end if;
  for item in select value from jsonb_array_elements(coalesce(p_changes->'books', '[]'::jsonb)) loop
    book_data := item->'data';
    if book_data->>'ownerId' is distinct from public.poy_actor_id()::text then
      raise exception 'Sem autorização para este livro.';
    end if;
    select * into current_book from public.poy_books where id = book_data->>'id' for update;
    if current_book.id is null then
      if item->>'expected' is not null then raise exception 'O livro foi removido. Atualize a página.'; end if;
      insert into public.poy_books(id, owner_id, visibility, data)
        values (book_data->>'id', public.poy_actor_id(), book_data->>'visibility', book_data);
    else
      if current_book.owner_id <> public.poy_actor_id() then raise exception 'Sem autorização.'; end if;
      if item->>'expected' is null or current_book.updated_at <> (item->>'expected')::timestamptz then
        raise exception 'O livro foi alterado noutro dispositivo. Guarde o rascunho e atualize a página.';
      end if;
      update public.poy_books set visibility = book_data->>'visibility', data = book_data,
        updated_at = clock_timestamp() where id = current_book.id;
    end if;
  end loop;
  for item in select value from jsonb_array_elements(coalesce(p_changes->'deleted', '[]'::jsonb)) loop
    select * into current_book from public.poy_books where id = item->>'id' for update;
    if current_book.id is null or current_book.owner_id <> public.poy_actor_id() then raise exception 'Livro indisponível.'; end if;
    if item->>'expected' is null or current_book.updated_at <> (item->>'expected')::timestamptz then
      raise exception 'O livro foi alterado noutro dispositivo. Atualize antes de eliminar.';
    end if;
    delete from public.poy_books where id = current_book.id;
  end loop;
  for item in select value from jsonb_array_elements(coalesce(p_changes->'requests', '[]'::jsonb)) loop
    insert into public.poy_contributions(id, book_id, sender_id, status, data)
      values (item->>'id', item->>'bookId', public.poy_actor_id(), 'pending', item);
  end loop;
  for item in select value from jsonb_array_elements(coalesce(p_changes->'decisions', '[]'::jsonb)) loop
    perform public.poy_decide(item->>'id', item->>'status');
  end loop;
end;
$$;
revoke all on function public.poy_commit(jsonb) from public;
grant execute on function public.poy_commit(jsonb) to poy_app;

commit;
