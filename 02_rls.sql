-- Politicas y permisos de acceso por rol.
-- las tablas de catálogo son de solo lectura para todos los usuarios autenticados
alter table rol                   disable row level security;
alter table estatus_usuario       disable row level security;
alter table estatus_cotizacion    disable row level security;
alter table estatus_actividad     disable row level security;
alter table regimen_fiscal        disable row level security;
alter table especialidad_contador disable row level security;
alter table categoria_servicio    disable row level security;
alter table servicio              disable row level security;
alter table servicio_categoria    disable row level security;
alter table tipo_documento        disable row level security;

grant select on
    rol,
    estatus_usuario,
    estatus_cotizacion,
    estatus_actividad,
    regimen_fiscal,
    especialidad_contador,
    categoria_servicio,
    servicio,
    servicio_categoria,
    tipo_documento
to authenticated;

-- las tablas operativas requieren RLS para aislar datos por despacho y rol
alter table despacho   enable row level security;
alter table usuario    enable row level security;
alter table cotizacion enable row level security;
alter table actividad  enable row level security;
alter table carpeta    enable row level security;
alter table documento  enable row level security;

grant select, insert, update, delete on
    despacho,
    usuario,
    cotizacion,
    actividad,
    carpeta,
    documento
to authenticated;


-- helpers usados dentro de las policies para no repetir lógica

create or replace function get_my_org_id()
returns uuid as $$
    select despacho_id from usuario where id = auth.uid();
$$ language sql stable security definer set search_path = public;

create or replace function get_my_role()
returns text as $$
    select lower(r.nombre)
    from rol r
    where r.id = (select rol_id from usuario where id = auth.uid());
$$ language sql stable security definer set search_path = public;

create or replace function is_contador_de(p_cliente_id uuid)
returns boolean as $$
    select exists (
        select 1 from usuario
        where id = p_cliente_id and contador_id = auth.uid()
    );
$$ language sql stable security definer set search_path = public;

-- evita recursión en la policy "cliente: ver a su contador asignado"
create or replace function get_my_contador_id()
returns uuid as $$
    select contador_id from usuario where id = auth.uid();
$$ language sql stable security definer set search_path = public;


-- despacho
create policy "owner: todas los despachos"
on despacho for all
using (get_my_role() = 'owner')
with check (get_my_role() = 'owner');

create policy "admin: ver su despacho"
on despacho for select
using (get_my_role() = 'admin' and id = get_my_org_id());

create policy "admin: actualizar su despacho"
on despacho for update
using (get_my_role() = 'admin' and id = get_my_org_id())
with check (id = get_my_org_id());

create policy "contador: ver su despacho"
on despacho for select
using (get_my_role() = 'contador' and id = get_my_org_id());

create policy "cliente: ver su despacho"
on despacho for select
using (get_my_role() = 'cliente' and id = get_my_org_id());


-- usuario
create policy "owner: control total usuarios"
on usuario for all
using (get_my_role() = 'owner')
with check (get_my_role() = 'owner');

create policy "admin: gestionar contadores y clientes de su despacho"
on usuario for all
using (
    get_my_role() = 'admin'
    and despacho_id = get_my_org_id()
    and rol_id in (select id from rol where nombre in ('contador', 'cliente'))
)
with check (
    despacho_id = get_my_org_id()
    and rol_id in (select id from rol where nombre in ('contador', 'cliente'))
);

create policy "todos: ver mi propio perfil"
on usuario for select
using (id = auth.uid());

create policy "todos: actualizar mi propio perfil"
on usuario for update
using (id = auth.uid())
with check (id = auth.uid());

create policy "contador: ver sus clientes asignados"
on usuario for select
using (get_my_role() = 'contador' and contador_id = auth.uid());

create policy "cliente: ver a su contador asignado"
on usuario for select
using (
    get_my_role() = 'cliente'
    and id = get_my_contador_id()
);


-- cotizacion
create policy "owner: control total cotizaciones"
on cotizacion for all
using (get_my_role() = 'owner')
with check (get_my_role() = 'owner');

create policy "admin: gestionar cotizaciones de su despacho"
on cotizacion for all
using (get_my_role() = 'admin' and despacho_id = get_my_org_id())
with check (despacho_id = get_my_org_id());

create policy "contador: ver cotizaciones de sus clientes"
on cotizacion for select
using (get_my_role() = 'contador' and is_contador_de(cliente_id));

create policy "cliente: ver mis cotizaciones"
on cotizacion for select
using (get_my_role() = 'cliente' and cliente_id = auth.uid());

create policy "cliente: crear cotizaciones"
on cotizacion for insert
with check (
    get_my_role() = 'cliente'
    and cliente_id = auth.uid()
    and despacho_id = get_my_org_id()
);

create policy "cliente: editar mis cotizaciones"
on cotizacion for update
using (get_my_role() = 'cliente' and cliente_id = auth.uid())
with check (cliente_id = auth.uid());


-- actividad
create policy "owner: control total actividades"
on actividad for all
using (get_my_role() = 'owner')
with check (get_my_role() = 'owner');

create policy "admin: gestionar actividades de su despacho"
on actividad for all
using (get_my_role() = 'admin' and despacho_id = get_my_org_id())
with check (get_my_role() = 'admin' and despacho_id = get_my_org_id());

create policy "contador: ver sus actividades asignadas"
on actividad for select
using (get_my_role() = 'contador' and contador_id = auth.uid());

create policy "contador: actualizar sus actividades asignadas"
on actividad for update
using (get_my_role() = 'contador' and contador_id = auth.uid())
with check (contador_id = auth.uid());

create policy "cliente: ver sus actividades"
on actividad for select
using (get_my_role() = 'cliente' and cliente_id = auth.uid());


-- documento
create policy "owner: control total documentos"
on documento for all
using (get_my_role() = 'owner')
with check (get_my_role() = 'owner');

create policy "admin: gestionar documentos de su despacho"
on documento for all
using (get_my_role() = 'admin' and despacho_id = get_my_org_id())
with check (despacho_id = get_my_org_id());

create policy "contador: ver documentos de sus actividades"
on documento for select
using (
    get_my_role() = 'contador'
    and actividad_id in (select id from actividad where contador_id = auth.uid())
);

create policy "contador: subir documentos a sus actividades"
on documento for insert
with check (
    get_my_role() = 'contador'
    and subido_por_id = auth.uid()
    and despacho_id = get_my_org_id()
    and carpeta_id is null
    and actividad_id in (select id from actividad where contador_id = auth.uid())
    and cliente_id = (select cliente_id from actividad where id = actividad_id)
);

create policy "cliente: ver mis documentos"
on documento for select
using (get_my_role() = 'cliente' and cliente_id = auth.uid());

create policy "cliente: subir mis documentos"
on documento for insert
with check (
    get_my_role() = 'cliente'
    and cliente_id = auth.uid()
    and subido_por_id = auth.uid()
    and despacho_id = get_my_org_id()
);


-- carpeta
create policy "owner: control total carpetas"
on carpeta for all
using (get_my_role() = 'owner')
with check (get_my_role() = 'owner');

create policy "admin: gestionar carpetas de su despacho"
on carpeta for all
using (get_my_role() = 'admin' and despacho_id = get_my_org_id())
with check (despacho_id = get_my_org_id());

create policy "contador: ver carpetas de sus clientes"
on carpeta for select
using (get_my_role() = 'contador' and is_contador_de(cliente_id));

create policy "cliente: ver mis carpetas"
on carpeta for select
using (get_my_role() = 'cliente' and cliente_id = auth.uid());

create policy "cliente: crear mis carpetas"
on carpeta for insert
with check (
    get_my_role() = 'cliente'
    and cliente_id = auth.uid()
    and despacho_id = get_my_org_id()
);
