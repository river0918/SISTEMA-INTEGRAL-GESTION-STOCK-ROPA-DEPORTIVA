
-- ETAPA II: VERIFICACION GENERAL DE CARGAS

SELECT 'marca' AS tabla, COUNT(*) AS registros FROM marca
UNION ALL
SELECT 'categoria', COUNT(*) FROM categoria
UNION ALL
SELECT 'talle', COUNT(*) FROM talle
UNION ALL
SELECT 'color', COUNT(*) FROM color
UNION ALL
SELECT 'proveedor', COUNT(*) FROM proveedor
UNION ALL
SELECT 'deposito', COUNT(*) FROM deposito
UNION ALL
SELECT 'producto', COUNT(*) FROM producto
UNION ALL
SELECT 'producto_variante', COUNT(*) FROM producto_variante
UNION ALL
SELECT 'stock', COUNT(*) FROM stock
UNION ALL
SELECT 'entrada', COUNT(*) FROM entrada
UNION ALL
SELECT 'detalle_entrada', COUNT(*) FROM detalle_entrada
UNION ALL
SELECT 'salida', COUNT(*) FROM salida
UNION ALL
SELECT 'detalle_salida', COUNT(*) FROM detalle_salida
UNION ALL
SELECT 'movimiento_stock', COUNT(*) FROM movimiento_stock
ORDER BY tabla;
