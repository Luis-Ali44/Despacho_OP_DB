-- Funcion y politicas de acceso al bucket de documentos.
create or replace function public.storage_documentos_autorizado(
    p_name text,
    p_bucket_id text
)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
    select p_bucket_id = 'documentos'
        and auth.uid() is not null
        and exists (
            select 1
            from public.documento d
            left join public.actividad a on a.id = d.actividad_id
            where d.ruta_archivo = p_name
              and (
                  (
                      split_part(p_name, '/', 1) = 'carpetas_generales'
                      and split_part(p_name, '/', 2) = d.cliente_id::text
                      and d.actividad_id is null
                  )
                  or (
                      split_part(p_name, '/', 1) = 'actividades'
                      and split_part(p_name, '/', 2) = d.actividad_id::text
                      and d.actividad_id is not null
                  )
              )
              and (
                  (
                      public.get_my_role() = 'admin'
                      and d.despacho_id = public.get_my_org_id()
                  )
                  or (
                      public.get_my_role() = 'contador'
                      and a.contador_id = auth.uid()
                  )
                  or (
                      public.get_my_role() = 'cliente'
                      and d.cliente_id = auth.uid()
                  )
              )
        );
$$;

revoke all on function public.storage_documentos_autorizado(text, text)
from public, anon;
grant execute on function public.storage_documentos_autorizado(text, text)
to authenticated;

drop policy if exists "documentos_bucket: owner total" on storage.objects;
create policy "documentos_bucket: owner total"
on storage.objects
for all
to authenticated
using (
    bucket_id = 'documentos'
    and public.get_my_role() = 'owner'
)
with check (
    bucket_id = 'documentos'
    and public.get_my_role() = 'owner'
);

drop policy if exists "documentos_bucket: admin org" on storage.objects;
create policy "documentos_bucket: admin org"
on storage.objects
for select
to authenticated
using (
    bucket_id = 'documentos'
    and public.get_my_role() = 'admin'
);

drop policy if exists "documentos_bucket: admin y contador lectura autenticados" on storage.objects;
create policy "documentos_bucket: admin y contador lectura autenticados"
on storage.objects
for select
to authenticated
using (
    bucket_id = 'documentos'
    and public.get_my_role() = any (array['admin', 'contador'])
);

drop policy if exists "documentos_bucket: contador actividades" on storage.objects;
create policy "documentos_bucket: contador actividades"
on storage.objects
for select
to authenticated
using (
    bucket_id = 'documentos'
    and public.storage_documentos_autorizado(name, bucket_id)
    and public.get_my_role() = 'contador'
);

drop policy if exists "documentos_bucket: cliente mis documentos" on storage.objects;
create policy "documentos_bucket: cliente mis documentos"
on storage.objects
for select
to authenticated
using (
    bucket_id = 'documentos'
    and public.storage_documentos_autorizado(name, bucket_id)
    and public.get_my_role() = 'cliente'
);

drop policy if exists "documentos_bucket: update por documento" on storage.objects;
create policy "documentos_bucket: update por documento"
on storage.objects
for update
to authenticated
using (
    bucket_id = 'documentos'
    and public.storage_documentos_autorizado(name, bucket_id)
)
with check (
    bucket_id = 'documentos'
    and public.storage_documentos_autorizado(name, bucket_id)
);

drop policy if exists "documentos_bucket: delete por documento" on storage.objects;
create policy "documentos_bucket: delete por documento"
on storage.objects
for delete
to authenticated
using (
    bucket_id = 'documentos'
    and public.storage_documentos_autorizado(name, bucket_id)
);

drop policy if exists "documentos_bucket: insert con documento valido" on storage.objects;
create policy "documentos_bucket: insert con documento valido"
on storage.objects
for insert
to authenticated
with check (
    bucket_id = 'documentos'
);
