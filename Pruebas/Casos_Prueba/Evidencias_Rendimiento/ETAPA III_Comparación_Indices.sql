
-- SIGERD - ETAPA III
-- COMPARACION DE RENDIMIENTO
-- Tabla: detalle_entrada

-- 1. PRUEBA SIN INDICES HABILITADOS

SET enable_indexscan = OFF;
SET enable_bitmapscan = OFF;

EXPLAIN ANALYZE
SELECT *
FROM detalle_entrada
WHERE id_entrada = 1;

-- 2. RESTABLECER CONFIGURACION DE LA SESIÓN

RESET enable_indexscan;
RESET enable_bitmapscan;

-- 3. PRUEBA PERMITIENDO EL USO DE INDICES

EXPLAIN ANALYZE
SELECT *
FROM detalle_entrada
WHERE id_entrada = 1;
