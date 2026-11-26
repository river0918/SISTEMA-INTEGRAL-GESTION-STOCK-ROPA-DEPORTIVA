
-- SIGERD
-- SCRIPT 01: Código SQL de creación de las 14 tablas
-- Archivo: 01_Creación_Estructura.sql

-- 1. MARCA

CREATE TABLE marca (
id_marca BIGINT GENERATED ALWAYS AS IDENTITY,
nombre VARCHAR(80) NOT NULL,
activo BOOLEAN NOT NULL DEFAULT TRUE,

CONSTRAINT pk_marca
PRIMARY KEY (id_marca),

CONSTRAINT uq_marca_nombre
UNIQUE (nombre)
);


-- 2. CATEGORIA

CREATE TABLE categoria (
id_categoria BIGINT GENERATED ALWAYS AS IDENTITY,
nombre VARCHAR(80) NOT NULL,
descripcion VARCHAR(200),
activo BOOLEAN NOT NULL DEFAULT TRUE,

CONSTRAINT pk_categoria
PRIMARY KEY (id_categoria),

CONSTRAINT uq_categoria_nombre
UNIQUE (nombre)
);


-- 3. TALLE

CREATE TABLE talle (
id_talle BIGINT GENERATED ALWAYS AS IDENTITY,
nombre VARCHAR(10) NOT NULL,
activo BOOLEAN NOT NULL DEFAULT TRUE,

CONSTRAINT pk_talle
PRIMARY KEY (id_talle),

CONSTRAINT uq_talle_nombre
UNIQUE (nombre)
);


-- 4. COLOR

CREATE TABLE color (
id_color BIGINT GENERATED ALWAYS AS IDENTITY,
nombre VARCHAR(40) NOT NULL,
activo BOOLEAN NOT NULL DEFAULT TRUE,

CONSTRAINT pk_color
PRIMARY KEY (id_color),

CONSTRAINT uq_color_nombre
UNIQUE (nombre)
);


-- 5. PROVEEDOR

CREATE TABLE proveedor (
id_proveedor BIGINT GENERATED ALWAYS AS IDENTITY,
razon_social VARCHAR(150) NOT NULL,
cuit VARCHAR(13) NOT NULL,
telefono VARCHAR(30),
email VARCHAR(120),
direccion VARCHAR(200),
activo BOOLEAN NOT NULL DEFAULT TRUE,

CONSTRAINT pk_proveedor
PRIMARY KEY (id_proveedor),

CONSTRAINT uq_proveedor_cuit
UNIQUE (cuit)
);


-- 6. DEPOSITO

CREATE TABLE deposito (
id_deposito BIGINT GENERATED ALWAYS AS IDENTITY,
nombre VARCHAR(100) NOT NULL,
direccion VARCHAR(200) NOT NULL,
capacidad INTEGER NOT NULL,

activo BOOLEAN NOT NULL DEFAULT TRUE,

CONSTRAINT pk_deposito
PRIMARY KEY (id_deposito),

CONSTRAINT uq_deposito_nombre
UNIQUE (nombre),

CONSTRAINT ck_deposito_capacidad
CHECK (capacidad > 0)
);


-- 7. PRODUCTO

CREATE TABLE producto (
id_producto BIGINT GENERATED ALWAYS AS IDENTITY,
codigo VARCHAR(30) NOT NULL,
nombre VARCHAR(120) NOT NULL,
descripcion VARCHAR(300),

id_marca BIGINT NOT NULL,
id_categoria BIGINT NOT NULL,

precio NUMERIC(12,2) NOT NULL,

activo BOOLEAN NOT NULL DEFAULT TRUE,

CONSTRAINT pk_producto
PRIMARY KEY (id_producto),

CONSTRAINT uq_producto_codigo
UNIQUE (codigo),

CONSTRAINT ck_producto_precio
CHECK (precio >= 0),

CONSTRAINT fk_producto_marca
FOREIGN KEY (id_marca)
REFERENCES marca(id_marca)
ON UPDATE CASCADE
ON DELETE RESTRICT,
CONSTRAINT fk_producto_categoria
FOREIGN KEY (id_categoria)
REFERENCES categoria(id_categoria)
ON UPDATE CASCADE
ON DELETE RESTRICT
);


-- 8. PRODUCTO_VARIANTE

CREATE TABLE producto_variante (
id_variante BIGINT GENERATED ALWAYS AS IDENTITY,

id_producto BIGINT NOT NULL,
id_talle BIGINT NOT NULL,
id_color BIGINT NOT NULL,

codigo_variante VARCHAR(40) NOT NULL,

activo BOOLEAN NOT NULL DEFAULT TRUE,

CONSTRAINT pk_producto_variante
PRIMARY KEY (id_variante),

CONSTRAINT uq_producto_variante_codigo
UNIQUE (codigo_variante),

CONSTRAINT uq_producto_variante_combinacion
UNIQUE (id_producto, id_talle, id_color),

CONSTRAINT fk_variante_producto
FOREIGN KEY (id_producto)
REFERENCES producto(id_producto)
ON UPDATE CASCADE
ON DELETE RESTRICT,

CONSTRAINT fk_variante_talle
FOREIGN KEY (id_talle)
REFERENCES talle(id_talle)
ON UPDATE CASCADE
ON DELETE RESTRICT,

CONSTRAINT fk_variante_color
FOREIGN KEY (id_color)
REFERENCES color(id_color)
ON UPDATE CASCADE
ON DELETE RESTRICT
);


-- 9. STOCK

CREATE TABLE stock (
id_stock BIGINT GENERATED ALWAYS AS IDENTITY,

id_variante BIGINT NOT NULL,
id_deposito BIGINT NOT NULL,

cantidad INTEGER NOT NULL,
fecha_actualizacion TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

CONSTRAINT pk_stock
PRIMARY KEY (id_stock),

CONSTRAINT uq_stock_variante_deposito
UNIQUE (id_variante, id_deposito),

CONSTRAINT ck_stock_cantidad
CHECK (cantidad >= 0),

CONSTRAINT fk_stock_variante
FOREIGN KEY (id_variante)
REFERENCES producto_variante(id_variante)
ON UPDATE CASCADE
ON DELETE RESTRICT,

CONSTRAINT fk_stock_deposito
FOREIGN KEY (id_deposito)
REFERENCES deposito(id_deposito)
ON UPDATE CASCADE
ON DELETE RESTRICT
);


-- 10. ENTRADA

CREATE TABLE entrada (
id_entrada BIGINT GENERATED ALWAYS AS IDENTITY,

id_proveedor BIGINT NOT NULL,
id_deposito BIGINT NOT NULL,

fecha_entrada TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

numero_comprobante VARCHAR(50),

observaciones VARCHAR(300),

CONSTRAINT pk_entrada
PRIMARY KEY (id_entrada),

CONSTRAINT uq_entrada_comprobante
UNIQUE (numero_comprobante),

CONSTRAINT fk_entrada_proveedor
FOREIGN KEY (id_proveedor)
REFERENCES proveedor(id_proveedor)
ON UPDATE CASCADE
ON DELETE RESTRICT,

CONSTRAINT fk_entrada_deposito
FOREIGN KEY (id_deposito)
REFERENCES deposito(id_deposito)
ON UPDATE CASCADE
ON DELETE RESTRICT
);


-- 11. DETALLE_ENTRADA

CREATE TABLE detalle_entrada (
id_detalle_entrada BIGINT GENERATED ALWAYS AS IDENTITY,
id_entrada BIGINT NOT NULL,
id_variante BIGINT NOT NULL,
cantidad INTEGER NOT NULL,
costo_unitario NUMERIC(12,2) NOT NULL,

CONSTRAINT pk_detalle_entrada
PRIMARY KEY (id_detalle_entrada),

CONSTRAINT ck_detalle_entrada_cantidad
CHECK (cantidad > 0),

CONSTRAINT ck_detalle_entrada_costo
CHECK (costo_unitario >= 0),

CONSTRAINT fk_detalle_entrada_entrada
FOREIGN KEY (id_entrada)
REFERENCES entrada(id_entrada)
ON UPDATE CASCADE
ON DELETE RESTRICT,

CONSTRAINT fk_detalle_entrada_variante
FOREIGN KEY (id_variante)
REFERENCES producto_variante(id_variante)
ON UPDATE CASCADE
ON DELETE RESTRICT
);


-- 12. SALIDA

CREATE TABLE salida (
id_salida BIGINT GENERATED ALWAYS AS IDENTITY,
id_deposito BIGINT NOT NULL,
fecha_salida TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
numero_comprobante VARCHAR(50),
observaciones VARCHAR(300),

CONSTRAINT pk_salida
PRIMARY KEY (id_salida),

CONSTRAINT uq_salida_comprobante
UNIQUE (numero_comprobante),

CONSTRAINT fk_salida_deposito
FOREIGN KEY (id_deposito)
REFERENCES deposito(id_deposito)
ON UPDATE CASCADE
ON DELETE RESTRICT
);


-- 13. DETALLE_SALIDA

CREATE TABLE detalle_salida (
id_detalle_salida BIGINT GENERATED ALWAYS AS IDENTITY,
id_salida BIGINT NOT NULL,
id_variante BIGINT NOT NULL,

cantidad INTEGER NOT NULL,

CONSTRAINT pk_detalle_salida
PRIMARY KEY (id_detalle_salida),

CONSTRAINT ck_detalle_salida_cantidad
CHECK (cantidad > 0),

CONSTRAINT fk_detalle_salida_salida
FOREIGN KEY (id_salida)
REFERENCES salida(id_salida)
ON UPDATE CASCADE
ON DELETE RESTRICT,

CONSTRAINT fk_detalle_salida_variante
FOREIGN KEY (id_variante)
REFERENCES producto_variante(id_variante)
ON UPDATE CASCADE
ON DELETE RESTRICT
);


-- 14. MOVIMIENTO_STOCK

CREATE TABLE movimiento_stock (
id_movimiento BIGINT GENERATED ALWAYS AS IDENTITY,
id_variante BIGINT NOT NULL,
id_deposito BIGINT NOT NULL,
tipo_movimiento VARCHAR(20) NOT NULL,
cantidad INTEGER NOT NULL,
fecha_movimiento TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
referencia VARCHAR(50),

CONSTRAINT pk_movimiento_stock
PRIMARY KEY (id_movimiento),

CONSTRAINT ck_movimiento_tipo
CHECK (tipo_movimiento IN ('ENTRADA', 'SALIDA')),

CONSTRAINT ck_movimiento_cantidad
CHECK (cantidad > 0),

CONSTRAINT fk_movimiento_variante
FOREIGN KEY (id_variante)
REFERENCES producto_variante(id_variante)
ON UPDATE CASCADE
ON DELETE RESTRICT,

CONSTRAINT fk_movimiento_deposito
FOREIGN KEY (id_deposito)
REFERENCES deposito(id_deposito)
ON UPDATE CASCADE
ON DELETE RESTRICT
);







