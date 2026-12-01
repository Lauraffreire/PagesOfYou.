-- Executar depois de ativar Better Auth e Data API para neondb.
begin;

revoke all on public.poy_accounts, public.poy_books, public.poy_contributions
  from public, anonymous, authenticated;
grant select on public.poy_books to anonymous, authenticated;
grant select on public.poy_contributions to authenticated;
alter policy contributions_read on public.poy_contributions to authenticated, poy_app;

create or replace function public.poy_actor_id()
returns uuid language sql stable security definer set search_path = '' as $$
  select id from public.poy_accounts where auth_subject = auth.user_id()::text;
$$;
grant execute on function public.poy_actor_id() to anonymous, authenticated;

create or replace function public.poy_my_account()
returns uuid language plpgsql security definer set search_path = '' as $$
declare
  subject text := auth.user_id()::text;
  account_id uuid;
begin
  if nullif(subject, '') is null then raise exception 'Inicie sessão.'; end if;
  insert into public.poy_accounts (auth_subject) values (subject)
    on conflict (auth_subject) do nothing;
  select id into account_id from public.poy_accounts where auth_subject = subject;
  return account_id;
end;
$$;
revoke all on function public.poy_my_account() from public, anonymous;
grant execute on function public.poy_my_account() to authenticated;
revoke all on function public.poy_decide(text, text) from anonymous, authenticated;

create or replace function public.poy_commit(p_changes jsonb)
returns void language plpgsql security definer set search_path = '' as $$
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
    if not exists (
      select 1 from public.poy_books where id = item->>'bookId' and visibility = 'public'
    ) then raise exception 'Livro indisponível.'; end if;
    insert into public.poy_contributions(id, book_id, sender_id, status, data)
      values (item->>'id', item->>'bookId', public.poy_actor_id(), 'pending', item);
  end loop;
  for item in select value from jsonb_array_elements(coalesce(p_changes->'decisions', '[]'::jsonb)) loop
    perform public.poy_decide(item->>'id', item->>'status');
  end loop;
end;
$$;
revoke all on function public.poy_commit(jsonb) from public, anonymous;
grant execute on function public.poy_commit(jsonb) to authenticated;

commit;
