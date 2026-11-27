# Datos – SIGERD

Esta carpeta se reserva para los archivos externos utilizados en la carga masiva de datos del proyecto.

En SIGERD no fue necesario utilizar archivos externos en formato CSV, Excel o TXT, ya que la generación y carga de los datos se realizó directamente desde PostgreSQL mediante scripts SQL.

Se utilizaron sentencias `INSERT INTO ... SELECT` y la función `generate_series()` para generar e incorporar registros de prueba en las tablas del sistema.

Los procedimientos de carga se encuentran documentados en el archivo `03_Carga_Datos.sql`, ubicado en la carpeta `Scripts_SQL`.
