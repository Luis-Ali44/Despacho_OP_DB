-- Definicion de tablas y relaciones base.
create table rol (
    id     uuid primary key default gen_random_uuid(),
    nombre varchar(255) not null
);

create table estatus_usuario (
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

create table regimen_fiscal (
    id     uuid    primary key default gen_random_uuid(),
    nombre varchar(255),
    activo boolean default true
);

create table especialidad_contador (
    id     uuid    primary key default gen_random_uuid(),
    nombre varchar(255) not null,
    activo boolean default true
);

create table categoria_servicio (
    id     uuid primary key default gen_random_uuid(),
    nombre varchar(255) not null
);

create table servicio (
    id     uuid    primary key default gen_random_uuid(),
    nombre varchar(255) not null,
    activo boolean
);

-- relacion muchos a muchos entre servicio y categoria_servicio
create table servicio_categoria (
    id                    uuid primary key default gen_random_uuid(),
    categoria_servicio_id uuid references categoria_servicio(id),
    servicio_id           uuid references servicio(id)
);

create table tipo_documento (
    id     uuid    primary key default gen_random_uuid(),
    nombre varchar(255) not null,
    activo boolean default true
);

create table despacho (
    id     uuid primary key default gen_random_uuid(),
    nombre varchar(255) not null
);

create table usuario (
    id                uuid primary key references auth.users(id),
    nombre            varchar(255) not null,
    apellido_paterno  varchar(255) not null,
    apellido_materno  varchar(255),
    email             varchar(255) unique not null,
    rfc               varchar(25),
    estatus_id        uuid references estatus_usuario(id),
    regimen_fiscal_id uuid references regimen_fiscal(id),
    rol_id            uuid references rol(id) not null,
    contador_id       uuid references usuario(id), -- contador asignado al cliente, null si no es cliente
    despacho_id       uuid references despacho(id),
    fecha_creacion    timestamp not null default now()
);

create table cotizacion (
    id                    uuid primary key default gen_random_uuid(),
    despacho_id           uuid references despacho(id) not null,
    titulo                varchar(255) not null,
    descripcion           text,
    precio                numeric(10,2),
    cliente_id            uuid references usuario(id) not null,
    estatus_id            uuid references estatus_cotizacion(id),
    servicio_categoria_id uuid references servicio_categoria(id),
    fecha_creacion        timestamp not null default now()
);

create table actividad (
    id              uuid primary key default gen_random_uuid(),
    despacho_id     uuid references despacho(id) not null,
    cotizacion_id   uuid references cotizacion(id) not null,
    cliente_id      uuid references usuario(id) not null,
    contador_id     uuid references usuario(id) not null,
    titulo          varchar(255) not null,
    descripcion     text,
    precio          numeric(10,2),
    estatus_id      uuid references estatus_actividad(id),
    fecha_creacion  timestamp not null default now()
);

create table carpeta (
    id              uuid primary key default gen_random_uuid(),
    despacho_id     uuid references despacho(id) not null,
    cliente_id      uuid references usuario(id) not null,
    nombre          varchar(255) not null default 'General',
    fecha_creacion  timestamp not null default now()
);

create table documento (
    id                uuid primary key default gen_random_uuid(),
    despacho_id       uuid references despacho(id) not null,
    cliente_id        uuid references usuario(id) not null,
    subido_por_id     uuid references usuario(id) not null,
    carpeta_id        uuid references carpeta(id),
    actividad_id      uuid references actividad(id),
    tipo_documento_id uuid references tipo_documento(id),
    nombre_archivo    varchar(255) not null,
    ruta_archivo      text not null,
    fecha_creacion    timestamp not null default now()
);
