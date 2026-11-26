
-- SIGERD - Sistema Integral de Gestion de Stock de Ropa Deportiva
-- ETAPA III: CONSULTAS SQL Y GENERACION DE REPORTES
-- Archivo: 04_Consultas_Reportes.sql
-- Consultas de analisis del inventario y operaciones.
-- CONSULTA 1: STOCK POR PRODUCTO, MARCA Y DEPOSITO

SELECT
p.codigo,
p.nombre AS producto,
m.nombre AS marca,
d.nombre AS deposito,
SUM(s.cantidad) AS stock_total
FROM producto p
JOIN marca m
ON p.id_marca = m.id_marca
JOIN producto_variante pv
ON p.id_producto = pv.id_producto
JOIN stock s
ON pv.id_variante = s.id_variante
JOIN deposito d
ON s.id_deposito = d.id_deposito
WHERE p.activo = TRUE
AND pv.activo = TRUE
AND d.activo = TRUE
GROUP BY
p.codigo,
p.nombre,
m.nombre,
d.nombre
ORDER BY
p.nombre,
d.nombre;

-- CONSULTA 2: ENTRADAS Y SALIDAS POR PERIODO

WITH resumen_entradas AS (
SELECT
DATE_TRUNC('month', e.fecha_entrada) AS periodo,
'ENTRADA' AS tipo_movimiento,
COUNT(DISTINCT e.id_entrada) AS cantidad_operaciones,
SUM(de.cantidad) AS unidades
FROM entrada e
JOIN detalle_entrada de
ON e.id_entrada = de.id_entrada
GROUP BY DATE_TRUNC('month', e.fecha_entrada)
),

resumen_salidas AS (
SELECT
DATE_TRUNC('month', s.fecha_salida) AS periodo,
'SALIDA' AS tipo_movimiento,
COUNT(DISTINCT s.id_salida) AS cantidad_operaciones,
SUM(ds.cantidad) AS unidades
FROM salida s
JOIN detalle_salida ds
ON s.id_salida = ds.id_salida
GROUP BY DATE_TRUNC('month', s.fecha_salida)
)

SELECT
periodo,
tipo_movimiento,
cantidad_operaciones,
unidades
FROM resumen_entradas

UNION ALL

SELECT
periodo,
tipo_movimiento,
cantidad_operaciones,
unidades
FROM resumen_salidas

ORDER BY periodo, tipo_movimiento;


-- CONSULTA 3: PRODUCTOS CON MAYOR MOVIMIENTO

SELECT
p.codigo,
p.nombre AS producto,
m.nombre AS marca,
COUNT(ms.id_movimiento) AS cantidad_movimientos,
SUM(ms.cantidad) AS unidades_movidas
FROM movimiento_stock ms
JOIN producto_variante pv
ON ms.id_variante = pv.id_variante
JOIN producto p
ON pv.id_producto = p.id_producto
JOIN marca m
ON p.id_marca = m.id_marca
GROUP BY
p.codigo,
p.nombre,
m.nombre
HAVING SUM(ms.cantidad) > 0
ORDER BY unidades_movidas DESC
LIMIT 10;

