-- SIGERD - ETAPA IV
--Archivo: 06_Seguridad_Roles.sql
--El script debe quedar organizado en este orden:
--1_Creación de los roles: administrador, operador y consulta
--2_Permisos de conexión a SIGERD y acceso al esquema
--3_Creación de las tres vistas
--4_Permisos del administrador
--5_Permisos del operador
--6_Permisos del rol de consulta sobre las vistas
--7_Consultas de verificación de permisos y pruebas
--Creación de los tres roles. Primero, se crearon los roles grupales:

DO $$
BEGIN
IF NOT EXISTS (
SELECT 1 FROM pg_roles
WHERE rolname = 'rol_administrador'
) THEN
CREATE ROLE rol_administrador NOLOGIN;
END IF;

IF NOT EXISTS (
SELECT 1 FROM pg_roles
WHERE rolname = 'rol_operador'
) THEN
CREATE ROLE rol_operador NOLOGIN;
END IF;

IF NOT EXISTS (
SELECT 1 FROM pg_roles
WHERE rolname = 'rol_consulta'
) THEN
CREATE ROLE rol_consulta NOLOGIN;
END IF;
END
$$;

--Permiso de conexión a la base de datos y acceso al esquema:

GRANT CONNECT ON DATABASE "SIGERD"
TO rol_administrador, rol_operador, rol_consulta;

GRANT USAGE, CREATE ON SCHEMA public
TO rol_administrador;

GRANT USAGE ON SCHEMA public
TO rol_operador, rol_consulta;

--Creación de las tres vistas
--Vista 1: Stock disponible
Esta vista relaciona producto, marca, categoría, variante, talle, color, stock y depósito.

CREATE OR REPLACE VIEW vista_stock_disponible AS
SELECT
    p.codigo,
    p.nombre AS producto,
    m.nombre AS marca,
    c.nombre AS categoria,
    pv.codigo_variante,
    t.nombre AS talle,
    co.nombre AS color,
    d.nombre AS deposito,
    s.cantidad AS stock_disponible,
    s.fecha_actualizacion
FROM stock s
JOIN producto_variante pv
    ON s.id_variante = pv.id_variante
JOIN producto p
    ON pv.id_producto = p.id_producto
JOIN marca m
    ON p.id_marca = m.id_marca
JOIN categoria c
    ON p.id_categoria = c.id_categoria
JOIN talle t
    ON pv.id_talle = t.id_talle
JOIN color co
    ON pv.id_color = co.id_color
JOIN deposito d
    ON s.id_deposito = d.id_deposito
WHERE p.activo = TRUE
  AND pv.activo = TRUE
  AND d.activo = TRUE;

--Vista 2: Entradas de mercadería

CREATE OR REPLACE VIEW vista_entradas AS
SELECT
    e.id_entrada,
    e.numero_comprobante,
    e.fecha_entrada,
    pr.razon_social AS proveedor,
    d.nombre AS deposito,
    p.codigo,
    p.nombre AS producto,
    pv.codigo_variante,
    t.nombre AS talle,
    co.nombre AS color,
    de.cantidad,
    de.costo_unitario
FROM entrada e
JOIN proveedor pr
    ON e.id_proveedor = pr.id_proveedor
JOIN deposito d
    ON e.id_deposito = d.id_deposito
JOIN detalle_entrada de
    ON e.id_entrada = de.id_entrada
JOIN producto_variante pv
    ON de.id_variante = pv.id_variante
JOIN producto p
    ON pv.id_producto = p.id_producto
JOIN talle t
    ON pv.id_talle = t.id_talle
JOIN color co
    ON pv.id_color = co.id_color;

--Vista 3: Salidas de mercadería

CREATE OR REPLACE VIEW vista_salidas AS
SELECT
    s.id_salida,
    s.numero_comprobante,
    s.fecha_salida,
    d.nombre AS deposito,
    p.codigo,
    p.nombre AS producto,
    pv.codigo_variante,
    t.nombre AS talle,
    co.nombre AS color,
    ds.cantidad
FROM salida s
JOIN deposito d
    ON s.id_deposito = d.id_deposito
JOIN detalle_salida ds
    ON s.id_salida = ds.id_salida
JOIN producto_variante pv
    ON ds.id_variante = pv.id_variante
JOIN producto p
    ON pv.id_producto = p.id_producto
JOIN talle t
    ON pv.id_talle = t.id_talle
JOIN color co
    ON pv.id_color = co.id_color;

-- Permisos del administrador:

GRANT ALL PRIVILEGES
ON ALL TABLES IN SCHEMA public
TO rol_administrador;

GRANT ALL PRIVILEGES
ON ALL SEQUENCES IN SCHEMA public
TO rol_administrador;

-- Permisos del operador:

GRANT SELECT
ON ALL TABLES IN SCHEMA public
TO rol_operador;

GRANT INSERT ON
    entrada,
    detalle_entrada,
    salida,
    detalle_salida,
    movimiento_stock
TO rol_operador;

GRANT UPDATE ON stock
TO rol_operador;

GRANT USAGE
ON ALL SEQUENCES IN SCHEMA public
TO rol_operador;

-- Permisos del rol de consulta sobre las vistas
-- Quitar acceso directo de lectura a las tablas

REVOKE ALL PRIVILEGES
ON ALL TABLES IN SCHEMA public
FROM rol_consulta;

-- Permitir consultas únicamente sobre las vistas

GRANT SELECT
ON vista_stock_disponible,
   vista_entradas,
   vista_salidas
TO rol_consulta;

-- 7. VERIFICACION DE PERMISOS Y PRUEBAS DE SEGURIDAD
-- 7.1. Revisión de privilegios asignados a los roles

SELECT
    grantee,
    table_name,
    privilege_type
FROM information_schema.role_table_grants
WHERE table_schema = 'public'
  AND grantee IN (
    'rol_administrador',
    'rol_operador',
    'rol_consulta'
    )
ORDER BY grantee, table_name, privilege_type;

-- 7.2. Verificación automatica de privilegios
-- sobre tablas y vistas mediante has_table_privilege()

SELECT
    rol,
    objeto,
    permiso,
    has_table_privilege(rol, objeto, permiso) AS concedido,
    esperado
FROM (
    VALUES
-- ADMINISTRADOR

    ('rol_administrador', 'public.stock', 'DELETE', TRUE),
    ('rol_administrador', 'public.producto', 'UPDATE', TRUE),

-- OPERADOR

    ('rol_operador', 'public.entrada', 'INSERT', TRUE),
    ('rol_operador', 'public.stock', 'UPDATE', TRUE),
    ('rol_operador', 'public.stock', 'DELETE', FALSE),
    ('rol_operador', 'public.producto', 'UPDATE', FALSE),

-- CONSULTA: RESTRICCIONES SOBRE TABLAS BASE 

    ('rol_consulta', 'public.producto', 'SELECT', FALSE),
    ('rol_consulta', 'public.stock', 'SELECT', FALSE),
    ('rol_consulta', 'public.stock', 'INSERT', FALSE),
    ('rol_consulta', 'public.stock', 'UPDATE', FALSE),
    ('rol_consulta', 'public.stock', 'DELETE', FALSE),

 -- CONSULTA: PERMISOS SOBRE LAS VISTAS

    ('rol_consulta', 'public.vista_stock_disponible', 'SELECT', TRUE),
    ('rol_consulta', 'public.vista_entradas', 'SELECT', TRUE),
    ('rol_consulta', 'public.vista_salidas', 'SELECT', TRUE)
    ) AS pruebas(rol, objeto, permiso, esperado);

--Resultado: las 14 verificaciones coincidieron
-- con los permisos esperados para los tres roles.

-- 7.3. Verificación de permisos sobre secuencias

SELECT
    has_sequence_privilege(
      'rol_administrador',
      'public.stock_id_stock_seq',
      'USAGE'
       ) AS administrador,

    has_sequence_privilege(
      'rol_operador',
      'public.stock_id_stock_seq',
      'USAGE'
      ) AS operador,

    has_sequence_privilege(
      'rol_consulta',
      'public.stock_id_stock_seq',
      'USAGE'
       ) AS consulta;

--Esto confirma los permisos de uso sobre la secuencia asociada a stock.id_stock.

-- 7.4. Pruebas funcionales de acceso del rol de consulta

-- Activar el rol de consulta
SET ROLE rol_consulta;

--Comprobar el rol activo
SELECT CURRENT_USER;

--Consultar las vistas autorizadas
SELECT * FROM vista_stock_disponible LIMIT 5;

SELECT * FROM vista_entradas LIMIT 5;

SELECT * FROM vista_salidas LIMIT 5;

-- Intenta acceder directamente a una tabla base
-- Esta consulta debe ser rechazada por falta de permisos

SELECT * FROM producto LIMIT 5;

-- Restablecer el rol anterior
RESET ROLE;

--Esta consulta permite comprobar que el rol puede acceder a las vistas autorizadas, pero no directamente a las tablas base.
