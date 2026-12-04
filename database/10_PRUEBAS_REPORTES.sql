-- Ejecutar F5 como HIDEFIT. Solo lectura. IDs de DATOS.sql: Ana=1, Laura=2.
-- Cambiar el ID de ejemplo si usa otros clientes. Periodo 0 = todo el historial.
SET DEFINE OFF
SET SERVEROUTPUT ON SIZE UNLIMITED
VARIABLE cliente NUMBER
VARIABLE dias NUMBER
EXEC :cliente := 1;
EXEC :dias := 0;
PROMPT === CLIENTE Y TOTAL HISTORICO ===
SELECT u.id_usuario,u.nombres,u.apellidos,u.correo,fn_total_compras_cliente(u.id_usuario) total_pagado
FROM usuario u JOIN cliente c ON c.id_usuario=u.id_usuario WHERE u.id_usuario=:cliente;
PROMPT === REPORTE WEB 1: COMPRAS POR CATEGORIA ===
VARIABLE rc REFCURSOR
EXEC pkg_app_reportes.por_categoria(:cliente,:dias,:rc);
PRINT rc
PROMPT === REPORTE WEB 2: PRODUCTOS MAS COMPRADOS ===
EXEC pkg_app_reportes.por_producto(:cliente,:dias,:rc);
PRINT rc
PROMPT === SERIE MENSUAL WEB ===
EXEC pkg_app_reportes.por_mes(:cliente,:dias,:rc);
PRINT rc
PROMPT === REPORTES DE VERSION ANTERIOR (TOTAL HISTORICO) ===
EXEC pkg_app_final.reporte_categorias(:cliente,:rc);
PRINT rc
EXEC pkg_app_final.reporte_productos(:cliente,:rc);
PRINT rc
PROMPT === FUNCION COMPRAS POR PROVEEDOR ===
SELECT id_proveedor,nombre,fn_total_compras_proveedor(id_proveedor) total_compras FROM proveedor ORDER BY id_proveedor;
PROMPT === FUNCIONES STOCK Y PAGOS DEL CLIENTE ===
-- La validacion del stock actual se interpreta para carritos y pedidos pendientes, no ventas historicas.
SELECT id_venta,estado,fn_validar_stock_venta(id_venta) stock_disponible,
fn_total_pagado_venta(id_venta) total_pagado FROM venta WHERE id_cliente=:cliente ORDER BY id_venta;
