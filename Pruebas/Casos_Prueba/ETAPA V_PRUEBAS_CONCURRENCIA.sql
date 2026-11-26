
-- ETAPA V - PRUEBA DE CONCURRENCIA
-- Registro de stock: id_stock = 1
-- Cantidad inicial: 41 unidades

-- SESION 1
-- Ejecutar en la primera ventana de pgAdmin.

BEGIN;

UPDATE stock
SET cantidad = cantidad + 10,
    fecha_actualizacion = CURRENT_TIMESTAMP
WHERE id_stock = 1;

-- Mantener abierta esta transaccion.
-- No ejecutar COMMIT todavia.

-- SESION 2
-- Ejecutar en una segunda ventana de pgAdmin
-- mientras la Sesion 1 sigue abierta.

BEGIN;

UPDATE stock
SET cantidad = cantidad + 5,
    fecha_actualizacion = CURRENT_TIMESTAMP
WHERE id_stock = 1;

-- Esta actualizacion queda esperando
-- hasta que la Sesion 1 libere el bloqueo.


-- VOLVER A SESION 1
-- Confirmar la primera actualizacion.

COMMIT;

-- VOLVER A SESION 2
-- Una vez que la actualizacion termine,
-- confirmar la segunda transaccion.

COMMIT;

-- VERIFICACION FINAL
-- Ejecutar en cualquiera de las sesiones.

SELECT
    id_stock,
    cantidad
FROM stock
WHERE id_stock = 1;

-- Resultado final informado: 56 unidades.
