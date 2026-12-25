-- Opt-in personal library. Photos belong in private storage, never public URLs.
create table public.nutriflow_libraries (
  owner_id uuid primary key references auth.users(id) on delete cascade,
  revision bigint not null check (revision > 0),
  payload jsonb not null check (jsonb_typeof(payload) = 'object'
    and octet_length(payload::text) <= 4194304),
  updated_at timestamptz not null default now()
);
alter table public.nutriflow_libraries enable row level security;
revoke all on public.nutriflow_libraries from public, anon, authenticated;
grant select on public.nutriflow_libraries to authenticated;
create policy read_own_library on public.nutriflow_libraries
  for select to authenticated using (owner_id = (select auth.uid()));

-- Only the signed-in owner can publish a snapshot. Revision 0 means first upload.
-- If stale, keep local edits and reconcile before retrying.
create function public.save_nutriflow_library(expected_revision bigint, snapshot jsonb)
returns bigint language plpgsql security definer set search_path = '' as $$
declare
  account uuid := auth.uid();
  saved bigint;
begin
  if account is null then
    raise exception 'authentication required' using errcode = '42501';
  end if;
  if expected_revision = 0 then
    insert into public.nutriflow_libraries(owner_id,revision,payload)
      values(account,1,snapshot) on conflict (owner_id) do nothing
      returning revision into saved;
  else
    update public.nutriflow_libraries
      set payload=snapshot, revision=revision+1, updated_at=now()
      where owner_id=account and revision=expected_revision
      returning revision into saved;
  end if;
  if saved is null then
    raise exception 'stale library revision' using errcode = 'P0001';
  end if;
  return saved;
end;
$$;
revoke all on function public.save_nutriflow_library(bigint,jsonb) from public,anon,authenticated;
grant execute on function public.save_nutriflow_library(bigint,jsonb) to authenticated;
