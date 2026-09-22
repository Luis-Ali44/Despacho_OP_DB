-- Funciones y triggers del flujo de usuarios, cotizaciones y asignaciones.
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
CREATE OR REPLACE FUNCTION fn_crear_usuario_publico()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $function$
DECLARE
    v_estatus_activo_id uuid;
BEGIN
    SELECT id
    INTO v_estatus_activo_id
    FROM public.estatus_usuario
    WHERE lower(trim(nombre)) = 'activo'
    ORDER BY id
    LIMIT 1;

    IF v_estatus_activo_id IS NULL THEN
        RAISE EXCEPTION 'No existe el estatus de usuario activo';
    END IF;

    INSERT INTO public.usuario (
        id,
        nombre,
        apellido_paterno,
        apellido_materno,
        email,
        rfc,
        estatus_id,
        regimen_fiscal_id,
        rol_id,
        contador_id,
        despacho_id
    ) VALUES (
        NEW.id,
        NEW.raw_user_meta_data->>'nombre',
        NEW.raw_user_meta_data->>'apellido_paterno',
        NULLIF(NEW.raw_user_meta_data->>'apellido_materno', ''),
        NEW.email,
        NULLIF(NEW.raw_user_meta_data->>'rfc', ''),
        v_estatus_activo_id,
        NULLIF(NEW.raw_user_meta_data->>'regimen_fiscal_id', '')::uuid,
        (NEW.raw_user_meta_data->>'rol_id')::uuid,
        NULLIF(NEW.raw_user_meta_data->>'contador_id', '')::uuid,
        NULLIF(NEW.raw_user_meta_data->>'despacho_id', '')::uuid
    );

    RETURN NEW;
END;
$function$;


create trigger trg_crear_usuario_publico
after insert on auth.users
for each row
execute function fn_crear_usuario_publico();


-- Reasigna el contador de un cliente y actualiza sus actividades.
create or replace function public.fn_reasignar_contador_cliente(
    p_cliente_id uuid,
    p_contador_id uuid
)
returns void
language plpgsql
security invoker
set search_path = public, pg_temp
as $$
declare
    v_despacho_id uuid;
    v_rol_cliente text;
    v_rol_contador text;
begin
    if auth.uid() is null or coalesce(public.get_my_role(), '') <> 'admin' then
        raise exception 'Solo un administrador puede reasignar el contador de un cliente'
            using errcode = '42501';
    end if;

    select u.despacho_id, lower(trim(r.nombre))
    into v_despacho_id, v_rol_cliente
    from public.usuario u
    join public.rol r on r.id = u.rol_id
    where u.id = p_cliente_id
    for update of u;

    if not found or v_rol_cliente <> 'cliente' then
        raise exception 'Cliente no encontrado'
            using errcode = 'P0002';
    end if;

    if v_despacho_id is distinct from public.get_my_org_id() then
        raise exception 'El cliente no pertenece al despacho del administrador'
            using errcode = '42501';
    end if;

    select lower(trim(r.nombre))
    into v_rol_contador
    from public.usuario u
    join public.rol r on r.id = u.rol_id
    where u.id = p_contador_id
      and u.despacho_id = v_despacho_id
    for update of u;

    if not found or v_rol_contador <> 'contador' then
        raise exception 'El contador no existe en el despacho del cliente'
            using errcode = '23503';
    end if;

    update public.usuario
    set contador_id = p_contador_id
    where id = p_cliente_id
      and despacho_id = v_despacho_id;

    update public.actividad
    set contador_id = p_contador_id
    where cliente_id = p_cliente_id
      and despacho_id = v_despacho_id;
end;
$$;

revoke all on function public.fn_reasignar_contador_cliente(uuid, uuid) from public, anon;
grant execute on function public.fn_reasignar_contador_cliente(uuid, uuid) to authenticated;
