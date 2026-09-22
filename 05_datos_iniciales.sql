-- Catalogos y datos iniciales para instalaciones nuevas.
insert into public.rol (nombre) values
    ('owner'),
    ('admin'),
    ('contador'),
    ('cliente');

insert into public.estatus_cotizacion (nombre) values
    ('pendiente'),
    ('aceptada'),
    ('rechazada'),
    ('cancelada');

insert into public.estatus_actividad (nombre) values
    ('pendiente'),
    ('en_proceso'),
    ('completada'),
    ('cancelada');

insert into public.estatus_usuario (nombre) values
    ('activo'),
    ('inactivo');


-- catálogo oficial SAT
insert into public.regimen_fiscal (nombre) values
    ('Sueldos y Salarios e Ingresos Asimilados a Salarios'),
    ('Actividades Empresariales y Profesionales'),
    ('Régimen Simplificado de Confianza (RESICO) - Persona Física'),
    ('Régimen Simplificado de Confianza (RESICO) - Persona Moral'),
    ('Incorporación Fiscal'),
    ('Arrendamiento y en General por Otorgar el Uso o Goce Temporal de Bienes Inmuebles'),
    ('Enajenación de Bienes'),
    ('Adquisición de Bienes'),
    ('Intereses'),
    ('Dividendos y en General por las Ganancias Distribuidas por Personas Morales'),
    ('Demás Ingresos'),
    ('Régimen General de Ley - Persona Moral'),
    ('Personas Morales con Fines no Lucrativos'),
    ('Sin obligaciones fiscales');


insert into public.especialidad_contador (nombre) values
    ('Declaración anual persona física'),
    ('Declaración anual persona moral'),
    ('Declaración mensual IVA'),
    ('Cálculo y pago de nómina'),
    ('IMSS / INFONAVIT'),
    ('Alta y baja en el SAT'),
    ('Cambio de régimen fiscal'),
    ('Contabilidad general'),
    ('Facturación electrónica (CFDI)'),
    ('Auditoría fiscal');


insert into public.categoria_servicio (nombre) values
    ('Fiscal'),
    ('Laboral'),
    ('Contable'),
    ('Constitución y trámites'),
    ('Facturación');


insert into public.servicio (nombre, activo) values
    -- Fiscal
    ('Declaración anual persona física',        true),
    ('Declaración anual persona moral',         true),
    ('Declaración mensual IVA',                 true),
    ('Declaración mensual ISR',                 true),
    ('Declaración informativa',                 true),
    ('Opinión de cumplimiento SAT',             true),
    ('Constancia de situación fiscal',          true),
    ('Cambio de régimen fiscal',                true),
    -- Laboral
    ('Cálculo de nómina',                       true),
    ('Alta de empleado IMSS',                   true),
    ('Baja de empleado IMSS',                   true),
    ('Pago de cuotas IMSS / INFONAVIT',         true),
    ('Liquidación de empleado',                 true),
    -- Contable
    ('Contabilidad mensual',                    true),
    ('Cierre contable anual',                   true),
    ('Conciliación bancaria',                   true),
    ('Estados financieros',                     true),
    -- Constitución y trámites
    ('Constitución de empresa (S.A. de C.V.)',  true),
    ('Alta en el SAT persona física',           true),
    ('Alta en el SAT persona moral',            true),
    ('Trámite de e.firma (FIEL)',               true),
    ('Renovación de e.firma',                   true),
    -- Facturación
    ('Emisión de facturas CFDI',                true),
    ('Cancelación de facturas CFDI',            true),
    ('Configuración de sello digital (CSD)',    true);


-- relaciona cada servicio con su categoría
insert into public.servicio_categoria (categoria_servicio_id, servicio_id)
select c.id, s.id
from public.categoria_servicio c, public.servicio s
where
    (c.nombre = 'Fiscal' and s.nombre in (
        'Declaración anual persona física',
        'Declaración anual persona moral',
        'Declaración mensual IVA',
        'Declaración mensual ISR',
        'Declaración informativa',
        'Opinión de cumplimiento SAT',
        'Constancia de situación fiscal',
        'Cambio de régimen fiscal'
    ))
    or
    (c.nombre = 'Laboral' and s.nombre in (
        'Cálculo de nómina',
        'Alta de empleado IMSS',
        'Baja de empleado IMSS',
        'Pago de cuotas IMSS / INFONAVIT',
        'Liquidación de empleado'
    ))
    or
    (c.nombre = 'Contable' and s.nombre in (
        'Contabilidad mensual',
        'Cierre contable anual',
        'Conciliación bancaria',
        'Estados financieros'
    ))
    or
    (c.nombre = 'Constitución y trámites' and s.nombre in (
        'Constitución de empresa (S.A. de C.V.)',
        'Alta en el SAT persona física',
        'Alta en el SAT persona moral',
        'Trámite de e.firma (FIEL)',
        'Renovación de e.firma'
    ))
    or
    (c.nombre = 'Facturación' and s.nombre in (
        'Emisión de facturas CFDI',
        'Cancelación de facturas CFDI',
        'Configuración de sello digital (CSD)'
    ));


insert into public.tipo_documento (nombre) values
    ('Identificación oficial (INE / Pasaporte)'),
    ('CURP'),
    ('RFC / Constancia de situación fiscal'),
    ('Comprobante de domicilio'),
    ('Estado de cuenta bancario'),
    ('Factura / CFDI'),
    ('Acta constitutiva'),
    ('Poder notarial'),
    ('Comprobante de ingresos'),
    ('Declaración fiscal'),
    ('Nómina / Recibo de pago'),
    ('Contrato'),
    ('Otro');


-- despachos de prueba
insert into public.despacho (nombre) values
    ('Despacho de Luis Ali'),
    ('Despacho de Juan Manuel'),
    ('Despacho de Luia Alberto');
