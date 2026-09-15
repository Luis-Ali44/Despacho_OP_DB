create table roles (
    id     uuid primary key default gen_random_uuid(),
    nombre varchar(255) not null
);

create table estatus_usuarios (
    id     uuid primary key default gen_random_uuid(),
    nombre varchar(255)
);

create table estatus_cotizacion (
    id     uuid primary key default gen_random_uuid(),
    nombre varchar(255)
);

create table estatus_actividad (
    id     uuid primary key default gen_random_uuid(),
    nombre varchar(255)
);

create table regimenes_fiscales (
    id     uuid    primary key default gen_random_uuid(),
    nombre varchar(255),
    activo boolean default true
);

create table especialidad_contador (
    id     uuid    primary key default gen_random_uuid(),
    nombre varchar(255) not null,
    activo boolean default true
);

create table categorias (
    id     uuid primary key default gen_random_uuid(),
    nombre varchar(255) not null
);

create table catalogo_actividades (
    id     uuid    primary key default gen_random_uuid(),
    nombre varchar(255) not null,
    activo boolean
);

-- relacion muchos a muchos entre catalogo_actividades y categorias
create table lista_actividades (
    id                    uuid primary key default gen_random_uuid(),
    categoria_id          uuid references categorias(id),
    catalogo_actividad_id uuid references catalogo_actividades(id)
);

create table categoria_documentos (
    id     uuid    primary key default gen_random_uuid(),
    nombre varchar(255) not null,
    activo boolean default true
);

create table organizaciones (
    id     uuid primary key default gen_random_uuid(),
    nombre varchar(255) not null
);

create table usuarios (
    id                uuid primary key references auth.users(id),
    nombre            varchar(255) not null,
    apellido_paterno  varchar(255) not null,
    email             varchar(255) unique not null,
    rfc               varchar(25),
    estatus_id        uuid references estatus_usuarios(id),
    regimen_fiscal_id uuid references regimenes_fiscales(id),
    rol_id            uuid references roles(id) not null,
    contador_id       uuid references usuarios(id), -- contador asignado al cliente, null si no es cliente
    organizacion_id   uuid references organizaciones(id),
    fecha_creacion    timestamp not null default now()
);

create table cotizaciones (
    id                    uuid primary key default gen_random_uuid(),
    organizacion_id       uuid references organizaciones(id) not null,
    titulo                varchar(255) not null,
    descripcion           text,
    precio                numeric(10,2),
    cliente_id            uuid references usuarios(id) not null,
    estatus_id            uuid references estatus_cotizacion(id),
    actividad_catalogo_id uuid references lista_actividades(id),
    fecha_creacion        timestamp not null default now()
);

create table actividades (
    id              uuid primary key default gen_random_uuid(),
    organizacion_id uuid references organizaciones(id) not null,
    cotizacion_id   uuid references cotizaciones(id) not null,
    cliente_id      uuid references usuarios(id) not null,
    contador_id     uuid references usuarios(id) not null,
    titulo          varchar(255) not null,
    descripcion     text,
    precio          numeric(10,2),
    estatus_id      uuid references estatus_actividad(id),
    fecha_creacion  timestamp not null default now()
);

create table carpetas (
    id              uuid primary key default gen_random_uuid(),
    organizacion_id uuid references organizaciones(id) not null,
    cliente_id      uuid references usuarios(id) not null,
    nombre          varchar(255) not null default 'General',
    fecha_creacion  timestamp not null default now()
);

create table documentos (
    id              uuid primary key default gen_random_uuid(),
    organizacion_id uuid references organizaciones(id) not null,
    cliente_id      uuid references usuarios(id) not null,
    subido_por_id   uuid references usuarios(id) not null,
    carpeta_id      uuid references carpetas(id),
    actividad_id    uuid references actividades(id),
    categoria_id    uuid references categoria_documentos(id),
    nombre_archivo  varchar(255) not null,
    ruta_archivo    text not null,
    fecha_creacion  timestamp not null default now()
);
