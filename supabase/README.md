# Scripts SQL

El esquema se mantiene como scripts agrupados para instalacion manual, no como
migraciones incrementales de Supabase.

Para crear una base nueva y vacia, ejecutar una sola vez y en este orden, desde
el SQL Editor:

1. `../01_tablas.sql`
2. `../02_rls.sql`
3. `../03_funciones_y_triggers.sql`
4. `../04_storage.sql`
5. `../05_datos_iniciales.sql`

Los scripts no son idempotentes: no volver a ejecutarlos sobre una base que ya
tenga estas tablas o datos. El bucket privado `documentos` se configura en
`config.toml`; debe existir antes de crear sus politicas.

La configuracion desactiva las migraciones y el seed automatico de la CLI.
No usar `supabase db push` ni `supabase db reset` para desplegar este esquema.
Para actualizar una base existente, aplicar manualmente solo el SQL del cambio
revisado y mantener estos scripts agrupados como referencia para instalaciones
nuevas. El historial de migraciones que ya existe en el proyecto remoto no se
modifica.
