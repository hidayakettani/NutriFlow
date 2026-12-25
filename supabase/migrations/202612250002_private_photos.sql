insert into storage.buckets (id, name, public, file_size_limit)
values ('nutriflow-photos', 'nutriflow-photos', false, 8388608);

create policy nutriflow_read_own on storage.objects for select to authenticated
using (bucket_id = 'nutriflow-photos' and (storage.foldername(name))[1] = (select auth.uid())::text);

create policy nutriflow_insert_own on storage.objects for insert to authenticated
with check (bucket_id = 'nutriflow-photos' and (storage.foldername(name))[1] = (select auth.uid())::text);
