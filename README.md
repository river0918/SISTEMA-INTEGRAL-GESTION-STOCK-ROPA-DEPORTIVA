# SIGERD — Sistema Integral de Gestión de Stock de Ropa Deportiva

## Descripción del proyecto

SIGERD es un sistema de gestión de stock de ropa deportiva desarrollado en PostgreSQL. Permite organizar productos, variantes, depósitos, proveedores y movimientos de inventario.

El proyecto busca aplicar conceptos de diseño de bases de datos, integridad, carga masiva, optimización, seguridad, transacciones y concurrencia.

## Objetivo

Diseñar e implementar una base de datos relacional que permita administrar productos y controlar las existencias y movimientos de stock en diferentes depósitos, aplicando los requisitos técnicos establecidos en el proyecto integrador.

## Tecnologías utilizadas

- PostgreSQL.
- SQL.
- PL/pgSQL (a implementar en la etapa correspondiente).

## Desarrollo por etapas

### Etapa I — Diseño e integridad de datos

Se diseñó e implementó el modelo relacional del sistema, compuesto por 14 tablas.

Se definieron claves primarias, claves foráneas, relaciones entre entidades y restricciones para mantener la integridad de los datos.

**Estado:** Implementada. Documentación pendiente de completar.

### Etapa II — Carga masiva de datos

Se realizaron cargas de datos para simular un entorno de operación con diferentes volúmenes de información.

Principales cantidades registradas:

| Tabla | Registros |
|---|---:|
| producto | 200 |
| producto_variante | 1.000 |
| stock | 3.000 |
| entrada | 5.000 |
| detalle_entrada | 15.000 |
| salida | 5.000 |
| detalle_salida | 15.000 |
| movimiento_stock | 29.997 |

La carga se realizó mediante operaciones SQL basadas en conjuntos de datos, utilizando `generate_series()`.

**Estado:** Implementada. Documentación pendiente de completar.

### Etapa III — Optimización y análisis de rendimiento

Se desarrollaron tres consultas para generar reportes:

1. Stock por producto, marca y depósito.
2. Entradas y salidas agrupadas por mes.
3. Productos con mayor movimiento de unidades.

También se implementaron cuatro índices adicionales:

- `idx_movimiento_fecha_tipo`
- `idx_stock_deposito`
- `idx_detalle_entrada_id_entrada`
- `idx_detalle_salida_id_salida`

Se realizó una comparación con `EXPLAIN ANALYZE` sobre la tabla `detalle_entrada`.

| Ejecución | Tiempo |
|---|---:|
| Búsqueda secuencial (Seq Scan) | 38,645 ms |
| Búsqueda con índice (Bitmap Scan) | 0,296 ms |

En esta prueba se observó una reducción aproximada del 99,23 % en el tiempo de ejecución.

**Estado:** Implementada. Documentación pendiente de completar.

### Etapa IV — Seguridad y control de acceso

Se implementarán roles y permisos para diferenciar los accesos de administración, operación y consulta. También se crearán vistas para controlar y simplificar el acceso a la información.

**Estado:** Pendiente.

### Etapa V — Funciones, procedimientos y concurrencia

Se implementarán funciones y procedimientos almacenados mediante PL/pgSQL. Se realizarán pruebas de transacciones y concurrencia para demostrar la atomicidad, consistencia y prevención de conflictos.

**Estado:** Pendiente.

## Estructura del repositorio

- `Documentacion/`: documentación del diseño y las decisiones técnicas.
- `ScriptsSQL/`: scripts de creación, restricciones, carga, consultas, índices, seguridad y programabilidad.
- `Datos/`: archivos de datos del proyecto, si corresponden.
- `Pruebas/`: evidencias de rendimiento y casos de prueba.
- `Video_Defensa/`: enlace a la presentación final.

## Estado general

Las etapas I, II y III se encuentran implementadas. Las etapas IV y V quedan pendientes de desarrollo.
