-- Cambia los correos por los de las personas que podrán editar
create table editores (email text primary key);
insert into editores values ('tu-correo@ejemplo.com'), ('otra-persona@ejemplo.com');
create table docs (ruta text primary key, datos jsonb not null);
alter table editores enable row level security;
alter table docs enable row level security;
grant select on editores to authenticated;
grant select on docs to anon, authenticated;
grant insert, update, delete on docs to authenticated;
create policy "ver mi permiso" on editores for select to authenticated using (email = auth.jwt()->>'email');
create policy "todos leen" on docs for select using (true);
create policy "editores escriben" on docs for all to authenticated
  using (exists (select 1 from editores where email = auth.jwt()->>'email'))
  with check (exists (select 1 from editores where email = auth.jwt()->>'email'));
insert into storage.buckets (id, name, public) values ('fotos', 'fotos', true);
create policy "editores suben fotos" on storage.objects for insert to authenticated
  with check (bucket_id = 'fotos' and exists (select 1 from editores where email = auth.jwt()->>'email'));
