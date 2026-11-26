
-- SIGERD - ETAPA III
--Archivo: 05_Indices.sql
-- Creacion y verificacion de indices estrategicos

-- 1. INDICE DE MOVIMIENTOS POR FECHA Y TIPO

CREATE INDEX IF NOT EXISTS idx_movimiento_fecha_tipo
ON movimiento_stock (fecha_movimiento, tipo_movimiento);


-- 2. INDICE DE STOCK POR DEPOSITO

CREATE INDEX IF NOT EXISTS idx_stock_deposito
ON stock (id_deposito);


-- 3. INDICE DE DETALLES DE ENTRADA

CREATE INDEX IF NOT EXISTS idx_detalle_entrada_id_entrada
ON detalle_entrada (id_entrada);


-- 4. INDICE DE DETALLES DE SALIDA

CREATE INDEX IF NOT EXISTS idx_detalle_salida_id_salida
ON detalle_salida (id_salida);


-- 5. VERIFICACION DE LOS INDICES IMPLEMENTADOS

SELECT
    tablename,
    indexname,
    indexdef
FROM pg_indexes
WHERE schemaname = 'public'
  AND indexname IN (
    'idx_movimiento_fecha_tipo',
    'idx_stock_deposito',
    'idx_detalle_entrada_id_entrada',
    'idx_detalle_salida_id_salida'
    )
ORDER BY tablename, indexname;


-- 6. REVISION GENERAL DE LOS INDICES DEL ESQUEMA

SELECT
    tablename,
    indexname,
    indexdef
FROM pg_indexes
WHERE schemaname = 'public'
ORDER BY tablename, indexname;
