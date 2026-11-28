# PROYECTO INTEGRADOR FINAL

## SIGERD — Sistema Integral de Gestión de Stock de Ropa Deportiva

**Alumno:** Luna Aníbal Germán  
**M.U. N.º:** 2296

---

## Descripción del proyecto

SIGERD es un sistema de gestión de stock de ropa deportiva desarrollado en PostgreSQL. Permite organizar productos, variantes, marcas, categorías, proveedores, depósitos y movimientos de inventario.

El proyecto tiene como finalidad aplicar los principales conceptos de diseño e implementación de bases de datos relacionales, integridad de datos, carga masiva, optimización de consultas, seguridad, transacciones y concurrencia.

## Objetivo

Diseñar e implementar una base de datos relacional que permita administrar productos y controlar las existencias y movimientos de stock en diferentes depósitos, cumpliendo los requisitos técnicos establecidos para el Proyecto Integrador de Bases de Datos.

## Tecnologías utilizadas

- PostgreSQL.
- SQL.
- PL/pgSQL.

## Desarrollo por etapas

### Etapa I — Diseño e integridad de datos

Se diseñó e implementó una base de datos relacional compuesta por **14 tablas**, que representan las principales entidades del sistema.

Se definieron claves primarias, claves foráneas, relaciones y restricciones de integridad, incluyendo condiciones de unicidad y validaciones de datos.

La documentación del modelo conceptual, el modelo relacional y el diseño técnico se encuentra en la carpeta `Documentacion/`.

**Estado: Implementada.**

### Etapa II — Carga masiva de datos

Se realizaron cargas masivas mediante scripts SQL, utilizando operaciones basadas en conjuntos de datos y la función `generate_series()`.

Entre los principales volúmenes registrados se encuentran:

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

La generación y carga de los datos se realizó directamente desde PostgreSQL, sin utilizar archivos externos CSV, Excel o TXT.

**Estado: Implementada.**

### Etapa III — Optimización y análisis de rendimiento

Se desarrollaron tres consultas avanzadas para generar reportes:

1. Stock por producto, marca y depósito.
2. Entradas y salidas agrupadas por período.
3. Productos con mayor movimiento de unidades.

Además, se implementaron cuatro índices adicionales:

- `idx_movimiento_fecha_tipo`
- `idx_stock_deposito`
- `idx_detalle_entrada_id_entrada`
- `idx_detalle_salida_id_salida`

Se realizó una comparación mediante `EXPLAIN ANALYZE` sobre la tabla `detalle_entrada`, evaluando la ejecución antes y después de incorporar el índice correspondiente.

| Ejecución | Tiempo |
|---|---:|
| Búsqueda secuencial (Seq Scan) | 38,645 ms |
| Búsqueda con índice (Bitmap Scan) | 0,296 ms |

En esta prueba se obtuvo una reducción aproximada del **99,23 % en el tiempo de ejecución**.

**Estado: Implementada.**

### Etapa IV — Seguridad y control de acceso

Se crearon roles para diferenciar los permisos de administración, operación y consulta:

- `rol_administrador`
- `rol_operador`
- `rol_consulta`

Se asignaron privilegios de acuerdo con las responsabilidades de cada rol y se realizaron consultas de verificación para comprobar los accesos permitidos y restringidos.

**Estado: Implementada.**

### Etapa V — Funciones, procedimientos, transacciones y concurrencia

Se desarrollaron funciones y procedimientos almacenados mediante PL/pgSQL para centralizar operaciones del sistema.

También se realizaron pruebas de transacciones utilizando `COMMIT` y `ROLLBACK`, y pruebas de concurrencia mediante sesiones independientes, con el objetivo de verificar el comportamiento de las operaciones y el control de las modificaciones sobre los datos.

**Estado: Implementada.**

## Estructura del repositorio

El repositorio se organiza de la siguiente manera:

- **`Documentacion/`**: contiene el modelo conceptual, el modelo relacional y el documento de diseño técnico del proyecto.
- **`Scripts_SQL/`**: contiene los siete archivos SQL utilizados para la creación de las tablas, restricciones, carga de datos, consultas, índices, seguridad y programabilidad.
- **`Datos/`**: contiene una explicación sobre la generación de datos directamente desde PostgreSQL, dado que no se utilizaron archivos externos para la carga.
- **`Pruebas/`**: reúne las evidencias y verificaciones realizadas durante el desarrollo. Se divide en:
  - `Evidencias_Rendimiento/`: contiene los scripts y las capturas de las pruebas de rendimiento.
  - `Casos_Prueba/`: contiene los scripts y las capturas correspondientes a las pruebas del sistema.
- **`Video_Defensa/`**: contiene el archivo `enlace_video.txt`, donde se incluye el enlace al video de presentación y defensa del proyecto.

## Estado general del proyecto

Las cinco etapas previstas para el Proyecto Integrador se encuentran implementadas. Se completaron el diseño de la base de datos, la carga masiva, la optimización y el análisis de rendimiento, la configuración de seguridad, y las pruebas de programabilidad, transacciones y concurrencia.

El repositorio reúne la documentación técnica, los scripts SQL y las evidencias correspondientes al desarrollo de SIGERD.


