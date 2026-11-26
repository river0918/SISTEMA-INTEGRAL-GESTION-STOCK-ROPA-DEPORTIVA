-- SIGERD
-- ETAPA V: PROGRAMABILIDAD MEDIANTE PL/pgSQL
-- Archivo: 07_Funciones_Procedimientos.sql
-- Funciones y procedimientos almacenados

-- 1. FUNCION: CONSULTAR STOCK

CREATE OR REPLACE FUNCTION public.fn_consultar_stock(
   p_id_variante BIGINT,
   p_id_deposito BIGINT
   )
RETURNS INTEGER
LANGUAGE plpgsql
AS $$
DECLARE
v_cantidad INTEGER;
BEGIN
SELECT cantidad
INTO v_cantidad
FROM stock
WHERE id_variante = p_id_variante
AND id_deposito = p_id_deposito;

IF NOT FOUND THEN
RAISE EXCEPTION
'No existe stock para la variante % en el deposito %',
p_id_variante,
p_id_deposito;
END IF;

RETURN v_cantidad;
END;
$$;

-- 2. PROCEDIMIENTO: REGISTRAR ENTRADA DE STOCK

CREATE OR REPLACE PROCEDURE public.sp_registrar_entrada_stock(
   p_id_proveedor BIGINT,
   p_id_deposito BIGINT,
   p_id_variante BIGINT,
   p_cantidad INTEGER,
   p_costo_unitario NUMERIC(12,2),
   p_numero_comprobante VARCHAR(50),
   p_observaciones VARCHAR(300)
   )
LANGUAGE plpgsql
AS $$
DECLARE
   v_id_entrada BIGINT;
   v_id_stock BIGINT;

BEGIN
-- Validar cantidad y costo

IF p_cantidad IS NULL OR p_cantidad <= 0 THEN
RAISE EXCEPTION 'La cantidad debe ser mayor que cero';
END IF;

IF p_costo_unitario IS NULL OR p_costo_unitario < 0 THEN
RAISE EXCEPTION 'El costo unitario no puede ser negativo';
END IF;

-- Buscar y bloquear el registro de stock

SELECT id_stock
INTO v_id_stock
FROM stock
WHERE id_variante = p_id_variante
AND id_deposito = p_id_deposito
FOR UPDATE;

IF NOT FOUND THEN
RAISE EXCEPTION
  'No existe stock para la variante % en el deposito %',
   p_id_variante,
   p_id_deposito;
END IF;

-- Registrar la entrada

INSERT INTO entrada (
    id_proveedor,
    id_deposito,
    numero_comprobante,
    observaciones
    )
VALUES (
    p_id_proveedor,
    p_id_deposito,
    p_numero_comprobante,
    p_observaciones
    )
RETURNING id_entrada INTO v_id_entrada;

-- Registrar el detalle

INSERT INTO detalle_entrada (
     id_entrada,
     id_variante,
     cantidad,
     costo_unitario
     )
VALUES (
     v_id_entrada,
     p_id_variante,
     p_cantidad,
     p_costo_unitario
     );

-- Actualizar el stock

UPDATE stock
SET cantidad = cantidad + p_cantidad,
    fecha_actualizacion = CURRENT_TIMESTAMP
WHERE id_stock = v_id_stock;

-- Registrar el movimiento

INSERT INTO movimiento_stock (
     id_variante,
     id_deposito,
     tipo_movimiento,
     cantidad,
     referencia
     )
VALUES (
     p_id_variante,
     p_id_deposito,
     'ENTRADA',
     p_cantidad,
     p_numero_comprobante
     );
END;
$$;



