-- =====================================================================
-- HIDEFIT - CONSULTAS.sql - EVIDENCIAS LABORATORIO BD II
-- Oracle 18c+ | Ejecutar como HIDEFIT/XEPDB1, con F5 (Run Script).
-- SOLO SELECT: no cambia registros, objetos ni permisos.
-- 4 filtros + 8 JOIN + 6 ORDER BY (3 simples, 3 agrupados)
-- + 3 subconsultas + 2 consultas al diccionario.
-- Los reportes con cursores estan en 02_REPORTES_PLSQL.sql.
-- =====================================================================
SET DEFINE OFF;
SET SERVEROUTPUT ON SIZE UNLIMITED;
SET SQLBLANKLINES ON;

PROMPT ===== A. CUATRO CONSULTAS CON WHERE =====

-- F01. Igualdad (=) y desigualdad (<>): productos activos de un codigo distinto.
SELECT p.id_producto, p.nombre, p.codigo_producto, p.estado
FROM producto p
WHERE p.estado = 'ACTIVO'
  AND p.codigo_producto <> 'BOT-001'
ORDER BY p.id_producto;

-- F02. BETWEEN: variantes dentro de un rango de precios en COP.
SELECT v.id_variante, v.sku, v.precio, v.stock_actual
FROM variante_producto v
WHERE v.precio BETWEEN 40000 AND 120000
ORDER BY v.precio, v.sku;

-- F03. LIKE e IN: catalogo de camisetas, hoodies y tops, por nombre.
SELECT p.id_producto, p.nombre, c.nombre_categoria, p.precio_base
FROM producto p
JOIN categoria c ON c.id_categoria = p.id_categoria
WHERE (UPPER(p.nombre) LIKE '%CAMISETA%'
       OR UPPER(p.nombre) LIKE '%TOP%')
  AND c.id_categoria IN (1, 5)
ORDER BY p.nombre;

-- F04. IS NULL: ventas que no han sido asignadas a ningun vendedor.
SELECT v.id_venta, v.id_cliente, v.fecha_venta, v.estado
FROM venta v
WHERE v.id_vendedor IS NULL
ORDER BY v.id_venta;

PROMPT ===== B. OCHO CONSULTAS JOIN (CROSS / INNER / LEFT / RIGHT) =====

-- J01. INNER JOIN: producto y su categoria (solo relaciones existentes).
SELECT p.codigo_producto, p.nombre, c.nombre_categoria
FROM producto p
INNER JOIN categoria c ON c.id_categoria = p.id_categoria
ORDER BY c.nombre_categoria, p.nombre;

-- J02. INNER JOIN de tres tablas: detalle del catalogo y su categoria.
SELECT c.nombre_categoria, p.nombre AS producto, v.sku, v.talla,
       v.color, v.precio, v.stock_actual
FROM categoria c
INNER JOIN producto p ON p.id_categoria = c.id_categoria
INNER JOIN variante_producto v ON v.id_producto = p.id_producto
ORDER BY p.nombre, v.sku;

-- J03. LEFT JOIN: todos los clientes, tengan ventas o no.
SELECT u.nombres || ' ' || u.apellidos AS cliente,
       v.id_venta, v.estado, v.total_venta
FROM cliente c
JOIN usuario u ON u.id_usuario = c.id_usuario
LEFT JOIN venta v ON v.id_cliente = c.id_usuario
ORDER BY u.nombres, v.id_venta;

-- J04. RIGHT JOIN: todos los proveedores aun sin variantes asignadas.
SELECT p.id_proveedor, p.nombre AS proveedor,
       s.id_variante, s.costo_referencial
FROM suministro s
RIGHT JOIN proveedor p ON p.id_proveedor = s.id_proveedor
ORDER BY p.id_proveedor, s.id_variante;

-- J05. CROSS JOIN: todas las combinaciones de 2 categorias y proveedores.
SELECT c.nombre_categoria, p.nombre AS proveedor
FROM categoria c
CROSS JOIN proveedor p
WHERE c.id_categoria IN (1, 2)
ORDER BY c.nombre_categoria, p.nombre;

-- J06. INNER JOIN: lineas de venta, variante y producto vendido.
SELECT vt.id_venta, pr.nombre, va.sku,
       d.num_linea, d.cantidad, d.precio_unitario, d.subtotal
FROM venta vt
INNER JOIN detalle_venta d ON d.id_venta = vt.id_venta
INNER JOIN variante_producto va ON va.id_variante = d.id_variante
INNER JOIN producto pr ON pr.id_producto = va.id_producto
ORDER BY vt.id_venta, d.num_linea;

-- J07. LEFT JOIN: pedidos con su pago, incluidos los no pagados.
SELECT v.id_venta, v.estado AS estado_venta, v.total_venta,
       p.id_pago, p.metodo, p.estado AS estado_pago, p.monto
FROM venta v
LEFT JOIN pago p ON p.id_venta = v.id_venta
ORDER BY v.id_venta, p.id_pago;

-- J08. INNER JOIN: detalle de compras y proveedor del suministro.
SELECT c.id_compra, pr.nombre AS proveedor, vp.sku,
       dc.num_linea, dc.cantidad, dc.precio_compra,
       dc.cantidad * dc.precio_compra AS subtotal_compra
FROM compra c
INNER JOIN proveedor pr ON pr.id_proveedor = c.id_proveedor
INNER JOIN detalle_compra dc ON dc.id_compra = c.id_compra
INNER JOIN suministro s ON s.id_proveedor = dc.id_proveedor
                            AND s.id_variante = dc.id_variante
INNER JOIN variante_producto vp ON vp.id_variante = s.id_variante
ORDER BY c.id_compra, dc.num_linea;

PROMPT ===== C. SEIS ORDENAMIENTOS: 3 SIMPLES, 3 CON AGRUPACIONES =====

-- O01. Ordenamiento simple, una columna.
SELECT id_producto, nombre, precio_base
FROM producto
ORDER BY nombre ASC;

-- O02. Ordenamiento simple, multiples columnas.
SELECT sku, color, talla, precio, stock_actual
FROM variante_producto
ORDER BY precio DESC, sku ASC;

-- O03. Ordenamiento simple, fecha e identificador.
SELECT id_venta, fecha_venta, estado, total_venta
FROM venta
ORDER BY fecha_venta DESC, id_venta DESC;

-- O04. GROUP BY + COUNT; ordenar categorias por cantidad de productos.
SELECT c.id_categoria, c.nombre_categoria,
       COUNT(p.id_producto) AS cantidad_productos
FROM categoria c
LEFT JOIN producto p ON p.id_categoria = c.id_categoria
GROUP BY c.id_categoria, c.nombre_categoria
ORDER BY cantidad_productos DESC, c.nombre_categoria ASC;

-- O05. GROUP BY + SUM + COUNT; ventas por estado.
SELECT v.estado, COUNT(*) AS cantidad_ventas,
       SUM(v.total_venta) AS total_cop,
       ROUND(AVG(v.total_venta), 2) AS promedio_cop
FROM venta v
GROUP BY v.estado
ORDER BY total_cop DESC, cantidad_ventas DESC;

-- O06. GROUP BY + SUM; valor de compras por proveedor.
SELECT p.id_proveedor, p.nombre AS proveedor,
       COUNT(c.id_compra) AS numero_compras,
       NVL(SUM(c.valor_total), 0) AS valor_compras_cop
FROM proveedor p
LEFT JOIN compra c ON c.id_proveedor = p.id_proveedor
GROUP BY p.id_proveedor, p.nombre
ORDER BY valor_compras_cop DESC, proveedor ASC;

PROMPT ===== D. TRES SUBCONSULTAS REQUERIDAS EN LA RUBRICA =====

-- S01. Subconsulta escalar correlacionada: precio por encima del promedio de su categoria.
SELECT p.nombre, p.precio_base, p.id_categoria
FROM producto p
WHERE p.precio_base > (
  SELECT AVG(p2.precio_base)
  FROM producto p2
  WHERE p2.id_categoria = p.id_categoria
)
ORDER BY p.id_categoria, p.precio_base DESC;

-- S02. EXISTS: clientes que si han realizado pedidos.
SELECT u.id_usuario, u.nombres, u.apellidos
FROM usuario u
WHERE EXISTS (
  SELECT 1 FROM venta v WHERE v.id_cliente = u.id_usuario
)
ORDER BY u.id_usuario;

-- S03. NOT EXISTS: variantes que no figuran en ninguna venta.
SELECT v.id_variante, v.sku, v.stock_actual
FROM variante_producto v
WHERE NOT EXISTS (
  SELECT 1 FROM detalle_venta d WHERE d.id_variante = v.id_variante
)
ORDER BY v.sku;

PROMPT ===== E. DOS CONSULTAS AL DICCIONARIO ORACLE =====

-- D01. Tablas del esquema y filas estimadas (NUM_ROWS depende de estadisticas).
SELECT table_name, num_rows
FROM user_tables
ORDER BY table_name;

-- D02. Procedimientos y funciones expuestos por los paquetes.
SELECT object_name AS paquete, procedure_name, object_type
FROM user_procedures
WHERE object_name LIKE 'PKG_%'
  AND procedure_name IS NOT NULL
ORDER BY object_name, procedure_name;

PROMPT ===== FIN CONSULTAS: 4 WHERE / 8 JOIN / 6 ORDER / 3 SUBCONSULTAS / 2 DICCIONARIO =====
