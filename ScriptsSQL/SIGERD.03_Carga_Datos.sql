-- SIGERD - Sistema Integral de Gestion de Stock de Ropa Deportiva
-- ETAPA II: CARGA Y PREPARACION DE DATOS
-- Archivo: 03_Carga_Datos.sql
-- Este archivo contiene los scripts definitivos de carga
-- de datos del sistema SIGERD.
-- Las cargas se realizan mediante operaciones SQL set-based y algunas cargas son                         -- reconstrucciones reproducibles, no copias exactas de los registros históricos. 
-- 1. CARGA DE DATOS MAESTROS


-- 1.1 MARCA

INSERT INTO marca (nombre)
VALUES
   ('Adidas'),
   ('Nike'),
   ('Puma'),
   ('Reebok'),
   ('Topper'),
   ('Fila');

-- 1.2 CATEGORIA

INSERT INTO categoria (nombre, descripcion)
VALUES
   ('Remeras', 'Remeras deportivas de diferentes materiales y diseños'),
   ('Pantalones', 'Pantalones deportivos y de entrenamiento'),
   ('Shorts', 'Shorts deportivos para entrenamiento y competencia'),
   ('Camperas', 'Camperas deportivas y de abrigo'),
   ('Buzos', 'Buzos deportivos y de entrenamiento'),
   ('Calzas', 'Calzas deportivas para entrenamiento');



-- 1.3 TALLE

INSERT INTO talle (nombre)
VALUES
   ('XS'),
   ('S'),
   ('M'),
   ('L');

-- 1.4 COLOR

INSERT INTO color (nombre)
VALUES
   ('Negro'),
   ('Blanco'),
   ('Azul'),
   ('Rojo');

-- 1.5 PROVEEDOR

INSERT INTO proveedor
   (razon_social, cuit, telefono, email, direccion)
VALUES
   ('Distribuidora Deportiva Norte','30-71234567-1','381-4567890',
   'contacto@ddnorte.com','Av. Belgrano 1250'),
   ('Indumentaria Deportiva Sur','30-72345678-2','351-4567891',
   'ventas@idsur.com','Av. Colon 850'),
   ('Textil Argentina S.A.','30-74567890-4','11-4567893',
   'ventas@textilargentina.com','Av. Rivadavia 2350');

-- 1.6 DEPOSITO

INSERT INTO deposito
   (nombre, direccion, capacidad)
VALUES
   ('Deposito Central','Av. Industrial 1000',10000),
   ('Deposito Norte','Ruta Nacional 38 Km 5',7500),
   ('Deposito Sur','Av. Circunvalacion 1500',8000);


-- 2. CARGA DE 200 PRODUCTOS
-- Generación de productos mediante generate_series().

INSERT INTO producto
   (codigo, nombre, descripcion, id_marca,
   id_categoria, precio, activo)

SELECT
   'PROD-' || LPAD(n::TEXT, 3, '0'),
   categorias[((n - 1) % 6) + 1]
   || ' ' || (((n - 1) % 6) + 1)
   || ' Modelo ' || LPAD(n::TEXT, 3, '0'),
   'Producto de '
   || categorias[((n - 1) % 6) + 1]
   || ' de la marca ' || (((n - 1) % 6) + 1),
   ((n - 1) % 6) + 1,
   ((n - 1) % 6) + 1,
   12000 + (n * 250),
TRUE
FROM generate_series(1, 200) AS serie(n),
(SELECT ARRAY[
   'Remeras',
   'Shorts',
   'Calzas',
   'Pantalones',
   'Buzos',
   'Camperas'
] AS categorias) AS datos;

-- FIN DE CARGA DE PRODUCTOS



-- 3. CARGA DE 1.000 VARIANTES DE PRODUCTOS
-- Se generan 5 variantes por producto:
-- 4 combinaciones del talle XS con los 4 colores.
-- 1 combinación adicional del talle S con el color 1.
-- Total: 200 productos x 5 variantes = 1.000.

INSERT INTO producto_variante
   (id_producto, id_talle, id_color, codigo_variante, activo)

SELECT
   p.id_producto,
   combinaciones.id_talle,
   combinaciones.id_color,
   p.codigo || '-T' || combinaciones.id_talle
   || '-C' || combinaciones.id_color,
TRUE

FROM producto p
CROSS JOIN (
SELECT
   1 AS id_talle,
   color AS id_color
FROM generate_series(1, 4) AS colores(color)

UNION ALL

SELECT
   2 AS id_talle,
   1 AS id_color
   ) AS combinaciones

ORDER BY
   p.id_producto,
   combinaciones.id_talle,
   combinaciones.id_color;

-- FIN DE CARGA DE VARIANTES


-- 4. CARGA DE 3.000 REGISTROS DE STOCK
-- Se genera un registro por cada variante y deposito
-- 1.000 variantes x 3 depositos = 3.000 registros
-- Las cantidades se generan entre 10 y 100 unidades
-- Se utiliza una expresión determinística para reproducir
-- las cantidades al ejecutar nuevamente el script

INSERT INTO stock
   (id_variante, id_deposito, cantidad, fecha_actualizacion)

SELECT
   pv.id_variante,
   d.id_deposito,
   10 + MOD(
ABS(
   hashtextextended(
   pv.id_variante::TEXT || '-' || d.id_deposito::TEXT,
   0
   )::NUMERIC
   ),
   91
   )::INTEGER,
CURRENT_TIMESTAMP

FROM producto_variante pv
CROSS JOIN deposito d

ORDER BY
   pv.id_variante,
   d.id_deposito;

-- FIN DE CARGA DE STOCK


-- 5. CARGA DE 5.000 REGISTROS DE ENTRADA
-- Se generan 3 entradas iniciales y 4.997 entradas masivas
-- Se conservan los identificadores históricos observados

INSERT INTO entrada
   (id_entrada, id_proveedor, id_deposito,
   fecha_entrada, numero_comprobante, observaciones)
OVERRIDING SYSTEM VALUE
VALUES
   (1, 1, 1, TIMESTAMP '2026-10-20 18:06:06.415736',
   'ENT-2026-001', 'Ingreso de mercaderia al deposito central'),
   (2, 2, 2, TIMESTAMP '2026-10-20 18:06:06.415736',
   'ENT-2026-002', 'Ingreso de mercaderia al deposito norte'),
   (3, 3, 3, TIMESTAMP '2026-10-20 18:06:06.415736',
   'ENT-2026-003', 'Ingreso de mercaderia al deposito sur');

INSERT INTO entrada
   (id_entrada, id_proveedor, id_deposito,
   fecha_entrada, numero_comprobante, observaciones)
OVERRIDING SYSTEM VALUE
SELECT
   5000 + n,
   ((n - 1) % 3) + 1,
   ((n - 1) % 3) + 1,
TIMESTAMP '2026-01-01 10:00:00'
   + ((n - 1) * INTERVAL '2 hours'),
   'ENT-MAS-' || LPAD(n::TEXT, 6, '0'),
   'Entrada generada para pruebas de volumen de SIGERD'
FROM generate_series(1, 4997) AS n;

-- Sincronización de la secuencia de identificadores

SELECT setval(
   pg_get_serial_sequence('public.entrada', 'id_entrada'),
   (SELECT MAX(id_entrada) FROM entrada),
   true
   );

-- 6. CARGA DE 15.000 REGISTROS DE DETALLE_ENTRADA
-- Se generan detalles para las 5.000 entradas
-- Se utilizan variantes existentes y cantidades entre 5 y 50
-- Los costos se generan entre 1.000 y 20.900
-- La distribución es reproducible, no una copia exacta
-- de los identificadores y valores históricos

WITH variantes AS (
SELECT
   id_variante,
ROW_NUMBER() OVER (ORDER BY id_variante) AS posicion
FROM producto_variante
   ),
   detalles AS (
SELECT
   e.id_entrada,
   g.n_detalle,
ROW_NUMBER() OVER (
ORDER BY e.id_entrada, g.n_detalle
   ) AS numero
FROM entrada e
CROSS JOIN LATERAL generate_series(
   1,
CASE
WHEN e.id_entrada IN (1, 2, 3) THEN 6
WHEN e.id_entrada BETWEEN 9989 AND 9997 THEN 2
ELSE 3
END
   ) AS g(n_detalle)
   )
INSERT INTO detalle_entrada
   (id_entrada, id_variante, cantidad, costo_unitario)
SELECT
   d.id_entrada,
   v.id_variante,
   5 + ((d.numero * 7) % 46),
   1000 + (((d.numero - 1) % 200) * 100)
FROM detalles d
INNER JOIN variantes v
ON v.posicion = ((d.numero - 1) % 1000) + 1;


-- 7. CARGA DE 5.000 REGISTROS DE SALIDA
-- Se generan 3 salidas iniciales y 4.997 salidas masivas

INSERT INTO salida
   (id_salida, id_deposito, fecha_salida,
   numero_comprobante, observaciones)
OVERRIDING SYSTEM VALUE
VALUES
   (1, 1, TIMESTAMP '2026-10-20 18:31:52.969837',
   'SAL-2026-001', 'Salida de mercaderia del deposito central'),
   (2, 2, TIMESTAMP '2026-10-20 18:31:52.969837',
   'SAL-2026-002', 'Salida de mercaderia del deposito norte'),
   (3, 3, TIMESTAMP '2026-10-20 18:31:52.969837',
   'SAL-2026-003', 'Salida de mercaderia del deposito sur');

INSERT INTO salida
   (id_salida, id_deposito, fecha_salida,
   numero_comprobante, observaciones)
OVERRIDING SYSTEM VALUE
SELECT
   6 + n,
   ((n - 1) % 3) + 1,
TIMESTAMP '2026-01-01 10:00:00'
   + ((n - 1) * INTERVAL '2 hours'),
   'SAL-MAS-' || LPAD(n::TEXT, 6, '0'),
   'Salida generada para pruebas de volumen de SIGERD'
FROM generate_series(1, 4997) AS n;

SELECT setval(
   pg_get_serial_sequence('public.salida', 'id_salida'),
(SELECT MAX(id_salida) FROM salida),
   true
   );


-- 8. CARGA DE 15.000 REGISTROS DE DETALLE_SALIDA
-- Se generan 3 detalles por cada salida.
-- Se utilizan variantes existentes y cantidades positivas

WITH variantes AS (
SELECT
   id_variante,
ROW_NUMBER() OVER (ORDER BY id_variante) AS posicion
FROM producto_variante
   ),
   detalles AS (
SELECT
   s.id_salida,
   g.n_detalle,
ROW_NUMBER() OVER (
ORDER BY s.id_salida, g.n_detalle
   ) AS numero
FROM salida s
CROSS JOIN LATERAL generate_series(1, 3) AS g(n_detalle)
   )
INSERT INTO detalle_salida
   (id_salida, id_variante, cantidad)
SELECT
   d.id_salida,
   v.id_variante,
   2 + (d.numero % 10)
FROM detalles d
INNER JOIN variantes v
ON v.posicion = ((d.numero - 1) % 1000) + 1;


-- 9. CARGA DE MOVIMIENTOS DE STOCK
-- Cada detalle de entrada o salida genera un movimiento
-- Movimientos de ENTRADA

INSERT INTO movimiento_stock
   (id_variante, id_deposito, tipo_movimiento,
   cantidad, fecha_movimiento, referencia)
SELECT
   de.id_variante,
   e.id_deposito,
'ENTRADA',
   de.cantidad,
   e.fecha_entrada,
   e.numero_comprobante
FROM detalle_entrada de
INNER JOIN entrada e
ON e.id_entrada = de.id_entrada;

-- Movimientos de SALIDA

INSERT INTO movimiento_stock
   (id_variante, id_deposito, tipo_movimiento,
   cantidad, fecha_movimiento, referencia)
SELECT
   ds.id_variante,
   s.id_deposito,
   'SALIDA',
   ds.cantidad,
   s.fecha_salida,
   s.numero_comprobante
FROM detalle_salida ds
INNER JOIN salida s
ON s.id_salida = ds.id_salida;

-- Sincronización de la secuencia

SELECT setval(
   pg_get_serial_sequence('public.movimiento_stock', 'id_movimiento'),
   (SELECT MAX(id_movimiento) FROM movimiento_stock),
   true
   );    



