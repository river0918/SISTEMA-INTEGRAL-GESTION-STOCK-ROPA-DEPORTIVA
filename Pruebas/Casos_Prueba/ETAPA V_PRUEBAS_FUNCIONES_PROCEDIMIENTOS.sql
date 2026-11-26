-- 1. Prueba de la funcion de consulta de stock

SELECT public.fn_consultar_stock(16, 1)
AS cantidad_disponible;
-- Resultado obtenido: 56

-- 2. Prueba del procedimiento almacenado

BEGIN;
CALL public.sp_registrar_entrada_stock(
  1,
  1,
  16,
  10,
  5000.00,
  'PRUEBA-ETAPA-V-001',
  'Prueba del procedimiento almacenado'
  );

-- Verificacion del stock

SELECT id_variante, id_deposito, cantidad
FROM stock
WHERE id_variante = 16
  AND id_deposito = 1;


-- Verificacion de la entrada

SELECT *
FROM entrada
WHERE numero_comprobante = 'PRUEBA-ETAPA-V-001';

-- Verificacion del detalle

SELECT de.*
FROM detalle_entrada de
INNER JOIN entrada e
    ON de.id_entrada = e.id_entrada
WHERE e.numero_comprobante = 'PRUEBA-ETAPA-V-001';

-- Verificacion del movimiento

SELECT *
FROM movimiento_stock
WHERE referencia = 'PRUEBA-ETAPA-V-001';

-- Reversion de la prueba

ROLLBACK;

-- 3. Verificaciones posteriores al ROLLBACK

SELECT id_variante, id_deposito, cantidad
FROM stock
WHERE id_variante = 16
  AND id_deposito = 1;

SELECT COUNT(*) AS entradas_prueba
FROM entrada
WHERE numero_comprobante = 'PRUEBA-ETAPA-V-001';

SELECT COUNT(*) AS movimientos_prueba
FROM movimiento_stock
WHERE referencia = 'PRUEBA-ETAPA-V-001';

-- Resultados esperados:
-- Stock: 56
-- Entradas de prueba: 0
-- Movimientos de prueba: 0

