-- al aceptar una cotización se crea automáticamente la actividad asignada al contador del cliente
create or replace function fn_convertir_cotizacion_en_actividad()
returns trigger as $$
declare
    v_estatus_aceptada_id            uuid;
    v_estatus_actividad_pendiente_id uuid;
    v_contador_id                    uuid;
begin
    select id into v_estatus_aceptada_id
    from estatus_cotizacion
    where lower(nombre) = 'aceptada';

    if new.estatus_id is distinct from v_estatus_aceptada_id then
        return new;
    end if;

    -- evitar duplicados si ya estaba en "aceptada"
    if old.estatus_id is not distinct from v_estatus_aceptada_id then
        return new;
    end if;

    -- evitar duplicados si ya existe una actividad para esta cotización
    if exists (select 1 from actividad where cotizacion_id = new.id) then
        return new;
    end if;

    select contador_id into v_contador_id
    from usuario
    where id = new.cliente_id;

    if v_contador_id is null then
        raise exception
            'El cliente % no tiene contador asignado, no se puede aceptar la cotizacion %',
            new.cliente_id, new.id;
    end if;

    select id into v_estatus_actividad_pendiente_id
    from estatus_actividad
    where lower(nombre) = 'pendiente';

    insert into actividad (
        despacho_id, cotizacion_id, cliente_id, contador_id,
        titulo, descripcion, precio, estatus_id
    ) values (
        new.despacho_id, new.id, new.cliente_id, v_contador_id,
        new.titulo, new.descripcion, new.precio, v_estatus_actividad_pendiente_id
    );

    return new;
end;
$$ language plpgsql security definer set search_path = public;


create trigger trg_cotizacion_aceptada
after update of estatus_id on cotizacion
for each row
execute function fn_convertir_cotizacion_en_actividad();


-- al crear un usuario en auth.users se inserta automáticamente en la tabla usuario
create or replace function fn_crear_usuario_publico()
returns trigger as $$
begin
    insert into public.usuario (
        id,
        nombre,
        apellido_paterno,
        apellido_materno,
        email,
        rfc,
        rol_id
    ) values (
        new.id,
        new.raw_user_meta_data->>'nombre',
        new.raw_user_meta_data->>'apellido_paterno',
        new.raw_user_meta_data->>'apellido_materno',
        new.email,
        new.raw_user_meta_data->>'rfc',
        (new.raw_user_meta_data->>'rol_id')::uuid
    );
    return new;
end;
$$ language plpgsql security definer set search_path = public;


create trigger trg_crear_usuario_publico
after insert on auth.users
for each row
execute function fn_crear_usuario_publico();
