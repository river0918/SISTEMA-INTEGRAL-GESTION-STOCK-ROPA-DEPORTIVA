
-- ETAPA V - PRUEBA DE SAVEPOINT
-- 1. Iniciar la transacción

BEGIN;

-- 2. Primer incremento: 56 a 59

UPDATE stock
SET cantidad = cantidad + 3,
    fecha_actualizacion = CURRENT_TIMESTAMP
WHERE id_variante = 16
  AND id_deposito = 1;

SELECT id_variante, id_deposito, cantidad
FROM stock
WHERE id_variante = 16
  AND id_deposito = 1;

-- 3. Establecer punto de recuperación

SAVEPOINT punto_control;

-- 4. Segundo incremento: 59 a 66

UPDATE stock
SET cantidad = cantidad + 7,
    fecha_actualizacion = CURRENT_TIMESTAMP
WHERE id_variante = 16
  AND id_deposito = 1;

SELECT id_variante, id_deposito, cantidad
FROM stock
WHERE id_variante = 16
  AND id_deposito = 1;

-- 5. Revertir solamente el segundo incremento

ROLLBACK TO SAVEPOINT punto_control;

SELECT id_variante, id_deposito, cantidad
FROM stock
WHERE id_variante = 16
  AND id_deposito = 1;

-- 6. Revertir toda la transacción

ROLLBACK;

-- 7. Verificar que se recuperó el valor original

SELECT id_variante, id_deposito, cantidad
FROM stock
WHERE id_variante = 16
  AND id_deposito = 1;
