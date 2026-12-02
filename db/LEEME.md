# Base de datos

1. Crear la base (una sola vez), por ejemplo desde pgAdmin o psql:

   ```sql
   CREATE DATABASE siclo_db;
   ```

2. Ejecutar `siclo_base_de_datos.sql` sobre `siclo_db`.
   Crea el esquema `siclo` con las 46 tablas, los índices, las vistas y los datos iniciales
   (empresa, áreas, empleados, productos y proveedores de ejemplo).

   ```
   psql -h localhost -p 5432 -U postgres -d siclo_db -f db/siclo_base_de_datos.sql
   ```

El script empieza con `DROP SCHEMA IF EXISTS siclo CASCADE`: volver a ejecutarlo deja la base como nueva.
