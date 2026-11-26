-- Verifica las columnas de las 14 tablas. Genera una consulta que permite visualizar 
-- todas las columnas de las tablas de SIGERD.

SELECT
COUNT(*) AS total_tablas
FROM information_schema.tables
WHERE table_schema = 'public'
AND table_type = 'BASE TABLE'
AND table_name IN (
   'marca',
   'categoria',
   'talle',
   'color',
   'proveedor',
   'deposito',
   'producto',
   'producto_variante',
   'stock',
   'entrada',
   'detalle_entrada',
   'salida',
   'detalle_salida',
   'movimiento_stock'
   );


-- ETAPA I: VERIFICACION DE RESTRICCIONES DE LAS 14 TABLAS

SELECT
   tc.table_name AS tabla,
   tc.constraint_name AS restriccion,
   tc.constraint_type AS tipo,

   k.columnas,

   c.tabla_referenciada,
   c.columnas_referenciadas

FROM information_schema.table_constraints tc

LEFT JOIN (
SELECT
   constraint_catalog,
   constraint_schema,
   constraint_name,
   table_schema,
   table_name,
STRING_AGG(
   column_name,
   ', ' ORDER BY ordinal_position
   ) AS columnas

FROM information_schema.key_column_usage

GROUP BY
   constraint_catalog,
   constraint_schema,
   constraint_name,
   table_schema,
   table_name
   ) k
ON k.constraint_catalog = tc.constraint_catalog
AND k.constraint_schema = tc.constraint_schema
AND k.constraint_name = tc.constraint_name
AND k.table_schema = tc.table_schema
AND k.table_name = tc.table_name

LEFT JOIN (
SELECT
   constraint_catalog,
   constraint_schema,
   constraint_name,
MIN(table_name) AS tabla_referenciada,
STRING_AGG(
   column_name,
   ', '
   ) AS columnas_referenciadas

FROM information_schema.constraint_column_usage

GROUP BY
   constraint_catalog,
   constraint_schema,
   constraint_name
   ) c
ON c.constraint_catalog = tc.constraint_catalog
AND c.constraint_schema = tc.constraint_schema
AND c.constraint_name = tc.constraint_name

WHERE tc.table_schema = 'public'
AND tc.table_name IN (
   'marca',
   'categoria',
   'talle',
   'color',
   'proveedor',
   'deposito',
   'producto',
   'producto_variante',
   'stock',
   'entrada',
   'detalle_entrada',
   'salida',
   'detalle_salida',
   'movimiento_stock'
   )
AND tc.constraint_name NOT LIKE '%_not_null'

ORDER BY
   tc.table_name,
   tc.constraint_type,
   tc.constraint_name;
