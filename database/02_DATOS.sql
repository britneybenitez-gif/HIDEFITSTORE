-- ============================================================================
-- HIDEFIT - DATOS.sql
-- PROYECTO LABORATORIO DE BASES DE DATOS II - ORACLE 18c+
-- ============================================================================
-- Ejecutar con F5 en SQL Developer DESPUES de DDL.sql, como usuario HIDEFIT.
-- Inserta datos basicos de usuarios, clientes, empleados, categorias,
-- productos, variantes, proveedores, suministros, compras, ventas y alertas.
-- Los detalles y movimientos se crean mediante paquetes PL/SQL: esto permite
-- respetar las reglas de negocio y los triggers del modelo Oracle.
-- Incluye los cinco reportes academicos, consultas al diccionario y verificaciones.
--
-- ADVERTENCIA: Es una carga INICIAL. No volver a ejecutar DATOS.sql sobre la
-- misma base poblada: se pueden duplicar IDs/operaciones y producir errores.
-- Usuarios de demostracion: contrasena Demo12345!, SOLO para pruebas locales.
-- ============================================================================
SET DEFINE OFF;
SET SERVEROUTPUT ON SIZE UNLIMITED;
SET SQLBLANKLINES ON;
PROMPT === HIDEFIT / DATOS.sql / INICIO ===

-- HIDEFIT / DATOS.sql: ejecutar DESPUES de DDL.sql.
-- Usuarios demo (todos con Demo12345!): ana@hidefit.test, luis@hidefit.test, admin@hidefit.test.
-- CAMBIAR las contrasenas de prueba antes de un despliegue publico.
SET SERVEROUTPUT ON SIZE UNLIMITED;
INSERT INTO usuario(id_usuario,nombres,apellidos,telefono,direccion,correo,password_hash) VALUES (1,'Ana','Diaz','3000000001','Cajibio, Cauca','ana@hidefit.test','$2y$10$pYode8vfuRh4FtFM5Sdh6ODipvfuqDxocnei86vvSgDRoVwcLZShC');
INSERT INTO usuario(id_usuario,nombres,apellidos,telefono,direccion,correo,password_hash) VALUES (2,'Laura','Torres','3000000002','Popayan, Cauca','laura@hidefit.test','$2y$10$pYode8vfuRh4FtFM5Sdh6ODipvfuqDxocnei86vvSgDRoVwcLZShC');
INSERT INTO usuario(id_usuario,nombres,apellidos,telefono,direccion,correo,password_hash) VALUES (3,'Luis','Paz','3000000003','Popayan, Cauca','luis@hidefit.test','$2y$10$pYode8vfuRh4FtFM5Sdh6ODipvfuqDxocnei86vvSgDRoVwcLZShC');
INSERT INTO usuario(id_usuario,nombres,apellidos,telefono,direccion,correo,password_hash) VALUES (4,'Carolina','Ruiz','3000000004','Popayan, Cauca','admin@hidefit.test','$2y$10$pYode8vfuRh4FtFM5Sdh6ODipvfuqDxocnei86vvSgDRoVwcLZShC');
INSERT INTO usuario(id_usuario,nombres,apellidos,telefono,direccion,correo,password_hash) VALUES (5,'Mario','Vega','3000000005','Piendamo, Cauca','mario@hidefit.test','$2y$10$pYode8vfuRh4FtFM5Sdh6ODipvfuqDxocnei86vvSgDRoVwcLZShC');
-- Segundo administrador de demostracion para evidenciar GESTIONA como M:N.
INSERT INTO usuario(id_usuario,nombres,apellidos,telefono,direccion,correo,password_hash) VALUES (6,'Andrea','Rojas','3000000006','Popayan, Cauca','admin2@hidefit.test','$2y$10$pYode8vfuRh4FtFM5Sdh6ODipvfuqDxocnei86vvSgDRoVwcLZShC');
INSERT INTO cliente(id_usuario) VALUES (1);
INSERT INTO cliente(id_usuario) VALUES (2);
INSERT INTO empleado(id_usuario,fecha_contratacion,salario_base) VALUES (3,DATE '2025-02-01',2100000);
INSERT INTO empleado(id_usuario,fecha_contratacion,salario_base) VALUES (4,DATE '2025-01-01',3500000);
INSERT INTO empleado(id_usuario,fecha_contratacion,salario_base) VALUES (5,DATE '2026-02-10',2000000);
INSERT INTO vendedor(id_usuario,comision_ventas) VALUES (3,3.5);
INSERT INTO vendedor(id_usuario,comision_ventas) VALUES (5,3);
INSERT INTO empleado(id_usuario,fecha_contratacion,salario_base) VALUES (6,DATE '2026-01-10',3300000);
INSERT INTO administrador(id_usuario,nivel_permisos) VALUES (4,9);
INSERT INTO administrador(id_usuario,nivel_permisos) VALUES (6,5);

INSERT INTO categoria VALUES (1,'Camisetas deportivas','Camisetas para entrenamiento');
INSERT INTO categoria VALUES (2,'Joggers','Pantalones deportivos');
INSERT INTO categoria VALUES (3,'Calzado deportivo','Calzado para entrenamiento');
INSERT INTO categoria VALUES (4,'Hoodies','Buzos deportivos');
INSERT INTO categoria VALUES (5,'Tops deportivos','Prendas superiores deportivas');
INSERT INTO categoria VALUES (6,'Chaquetas deportivas','Chaquetas de entrenamiento');
INSERT INTO categoria VALUES (7,'Guantes deportivos','Accesorios de manos');
INSERT INTO categoria VALUES (8,'Termos y botellas','Hidratacion');

INSERT INTO producto(id_producto,id_categoria,codigo_producto,nombre,marca,precio_base,descripcion) VALUES (1,1,'CAM-001','Camiseta deportiva','FitWear',45000,'Camiseta de secado rapido');
INSERT INTO producto(id_producto,id_categoria,codigo_producto,nombre,marca,precio_base,descripcion) VALUES (2,2,'JOG-001','Jogger running','FitWear',75000,'Jogger elastico');
INSERT INTO producto(id_producto,id_categoria,codigo_producto,nombre,marca,precio_base,descripcion) VALUES (3,3,'CAL-001','Zapatillas training','RunnerPro',180000,'Zapatillas deportivas');
INSERT INTO producto(id_producto,id_categoria,codigo_producto,nombre,marca,precio_base,descripcion) VALUES (4,4,'HOD-001','Hoodie unisex','FitWear',95000,'Hoodie termico');
INSERT INTO producto(id_producto,id_categoria,codigo_producto,nombre,marca,precio_base,descripcion) VALUES (5,5,'TOP-001','Top entrenamiento','FitWear',60000,'Top de entrenamiento');
INSERT INTO producto(id_producto,id_categoria,codigo_producto,nombre,marca,precio_base,descripcion) VALUES (6,6,'CHA-001','Chaqueta deportiva','StormSport',120000,'Chaqueta cortavientos');
INSERT INTO producto(id_producto,id_categoria,codigo_producto,nombre,marca,precio_base,descripcion) VALUES (7,7,'GUA-001','Guantes entrenamiento','GripZone',20000,'Guantes antideslizantes');
INSERT INTO producto(id_producto,id_categoria,codigo_producto,nombre,marca,precio_base,descripcion) VALUES (8,8,'BOT-001','Botella deportiva','AquaSport',18000,'Botella reutilizable');

-- GESTIONA: las combinaciones son unicas (PK compuesta).
-- Admin 4 y admin 6 gestionan algunos de los mismos productos:
-- esto evidencia la cardinalidad N:M de ADMINISTRADOR -- PRODUCTO.
INSERT INTO administrador_producto(id_administrador,id_producto) VALUES (4,1);
INSERT INTO administrador_producto(id_administrador,id_producto) VALUES (4,2);
INSERT INTO administrador_producto(id_administrador,id_producto) VALUES (4,3);
INSERT INTO administrador_producto(id_administrador,id_producto) VALUES (4,4);
INSERT INTO administrador_producto(id_administrador,id_producto) VALUES (4,5);
INSERT INTO administrador_producto(id_administrador,id_producto) VALUES (4,6);
INSERT INTO administrador_producto(id_administrador,id_producto) VALUES (4,7);
INSERT INTO administrador_producto(id_administrador,id_producto) VALUES (4,8);
INSERT INTO administrador_producto(id_administrador,id_producto) VALUES (6,1);
INSERT INTO administrador_producto(id_administrador,id_producto) VALUES (6,2);
INSERT INTO administrador_producto(id_administrador,id_producto) VALUES (6,3);

INSERT INTO variante_producto(id_variante,id_producto,sku,talla,color,precio,stock_minimo) VALUES (1,1,'CAM-NEG-M','M','Negro',45000,5);
INSERT INTO variante_producto(id_variante,id_producto,sku,talla,color,precio,stock_minimo) VALUES (2,1,'CAM-AZU-L','L','Azul',48000,5);
INSERT INTO variante_producto(id_variante,id_producto,sku,talla,color,precio,stock_minimo) VALUES (3,2,'JOG-NEG-M','M','Negro',75000,4);
INSERT INTO variante_producto(id_variante,id_producto,sku,talla,color,precio,stock_minimo) VALUES (4,3,'CAL-BLA-38','38','Blanco',180000,3);
INSERT INTO variante_producto(id_variante,id_producto,sku,talla,color,precio,stock_minimo) VALUES (5,4,'HOD-GRI-L','L','Gris',95000,3);
INSERT INTO variante_producto(id_variante,id_producto,sku,talla,color,precio,stock_minimo) VALUES (6,5,'TOP-ROS-S','S','Rosado',60000,4);
INSERT INTO variante_producto(id_variante,id_producto,sku,talla,color,precio,stock_minimo) VALUES (7,6,'CHA-NEG-M','M','Negro',120000,4);
INSERT INTO variante_producto(id_variante,id_producto,sku,talla,color,precio,stock_minimo) VALUES (8,7,'GUA-NEG-U','Unica','Negro',20000,2);
INSERT INTO variante_producto(id_variante,id_producto,sku,talla,color,precio,stock_minimo) VALUES (9,8,'BOT-AZU-U','Unica','Azul',18000,2);

INSERT INTO proveedor(id_proveedor,nit,nombre,telefono,correo,direccion) VALUES (1,'900111222-1','Distribuidora Deportes Cauca','6028000001','ventas1@proveedor.test','Cauca, Colombia');
INSERT INTO proveedor(id_proveedor,nit,nombre,telefono,correo,direccion) VALUES (2,'900333444-2','Comercializadora Sport Colombia','6028000002','ventas2@proveedor.test','Cauca, Colombia');
INSERT INTO proveedor(id_proveedor,nit,nombre,telefono,correo,direccion) VALUES (3,'900555666-3','Mayorista Sport Sur','6028000003','ventas3@proveedor.test','Cauca, Colombia');
INSERT INTO suministro VALUES (1,1,25000);
INSERT INTO suministro VALUES (1,2,27000);
INSERT INTO suministro VALUES (1,3,40000);
INSERT INTO suministro VALUES (1,4,100000);
INSERT INTO suministro VALUES (1,5,55000);
INSERT INTO suministro VALUES (2,2,26000);
INSERT INTO suministro VALUES (2,3,38000);
INSERT INTO suministro VALUES (2,6,32000);
INSERT INTO suministro VALUES (2,7,68000);
INSERT INTO suministro VALUES (2,8,12000);
INSERT INTO suministro VALUES (2,9,9500);
INSERT INTO suministro VALUES (3,1,24000);
INSERT INTO suministro VALUES (3,4,95000);
INSERT INTO suministro VALUES (3,5,50000);
INSERT INTO suministro VALUES (3,7,65000);

-- Tres compras, dos aprobadas y una en borrador.
INSERT INTO compra(id_compra,id_proveedor,fecha_compra) VALUES (101,1,SYSDATE-15);
INSERT INTO compra(id_compra,id_proveedor,fecha_compra) VALUES (102,2,SYSDATE-7);
INSERT INTO compra(id_compra,id_proveedor,fecha_compra) VALUES (103,3,SYSDATE-2);
BEGIN
 pkg_compra.agregar_detalle(101,1,30,25000);
 pkg_compra.agregar_detalle(101,3,10,40000);
 pkg_compra.agregar_detalle(101,4,12,100000);
 pkg_compra.agregar_detalle(102,6,5,32000);
 pkg_compra.agregar_detalle(102,7,5,68000);
 pkg_compra.agregar_detalle(103,5,6,50000);
 pkg_compra.aprobar(101);
 pkg_compra.aprobar(102);
END;
/
-- Una venta pagada, una pendiente y un carrito sin pagar.
INSERT INTO venta(id_venta,id_cliente,id_vendedor,fecha_venta,direccion_envio) VALUES (301,1,3,SYSDATE-2,'Cajibio, Cauca');
INSERT INTO venta(id_venta,id_cliente,id_vendedor,fecha_venta,direccion_envio) VALUES (302,2,NULL,SYSDATE-1,'Popayan, Cauca');
INSERT INTO venta(id_venta,id_cliente,id_vendedor,fecha_venta,direccion_envio) VALUES (303,1,NULL,SYSDATE,'Cajibio, Cauca');
DECLARE v_pago NUMBER; BEGIN
 pkg_venta.agregar_detalle(301,1,2);
 pkg_venta.agregar_detalle(301,3,1);
 pkg_venta.confirmar(301);
 pkg_venta.registrar_pago(301,165000,'TRANSFERENCIA','APROBADO',v_pago);
 pkg_venta.agregar_detalle(302,6,2);
 pkg_venta.confirmar(302);
 pkg_venta.agregar_detalle(303,4,1);
END;
/
-- Alertas iniciales para variantes que aun no tuvieron movimiento.
INSERT INTO alerta_reabastecimiento(id_alerta,id_variante,estado_alerta,descripcion)
SELECT seq_alerta.NEXTVAL,v.id_variante,'PENDIENTE','Stock bajo el minimo de demostracion'
FROM variante_producto v
WHERE v.stock_actual<=v.stock_minimo AND NOT EXISTS
 (SELECT 1 FROM alerta_reabastecimiento a WHERE a.id_variante=v.id_variante AND a.estado_alerta='PENDIENTE');
COMMIT;
PROMPT === DATOS DEMOSTRATIVOS INSERTADOS Y COMMIT REALIZADO ===


-- ====================================================================
-- 4. CINCO REPORTES PL/SQL CON CURSORES Y TIPOS COMPUESTOS
-- ====================================================================

-- 5 BLOQUES ANONIMOS DE REPORTES. Ejecutar F5 con SERVEROUTPUT ON.
-- Cubre 4 cursores explicitos (2 parametrizados), RECORD, TABLE, BULK COLLECT,
-- IF, CASE, WHILE, LOOP / EXIT y FOR ... IN (equivalente PL/SQL al FOR EACH).
SET SERVEROUTPUT ON SIZE UNLIMITED;

PROMPT ==== REPORTE 1: VENTAS PAGADAS POR PERIODO / CURSOR PARAMETRIZADO ====
DECLARE
 CURSOR c_ventas(p_inicio DATE,p_fin DATE) IS
  SELECT v.id_venta,v.fecha_venta,v.cliente,v.total_venta,v.unidades
  FROM vw_resumen_ventas v
  WHERE v.estado IN ('PAGADO','ENVIADO','ENTREGADO')
    AND v.fecha_venta >= p_inicio AND v.fecha_venta < p_fin+1
  ORDER BY v.fecha_venta DESC,v.id_venta DESC;
 v_cuenta NUMBER:=0; v_total NUMBER:=0;
BEGIN
 FOR r IN c_ventas(TRUNC(SYSDATE)-30,TRUNC(SYSDATE)) LOOP
  DBMS_OUTPUT.PUT_LINE('Venta #'||r.id_venta||' | '||r.cliente||' | '||TO_CHAR(r.total_venta,'FM999G999G999D00','NLS_NUMERIC_CHARACTERS='',.''')||' COP');
  v_cuenta:=v_cuenta+1; v_total:=v_total+r.total_venta;
 END LOOP;
 IF v_cuenta=0 THEN DBMS_OUTPUT.PUT_LINE('Sin ventas pagadas en el periodo');
 ELSE DBMS_OUTPUT.PUT_LINE('Total de ventas: '||v_cuenta||' | COP: '||v_total); END IF;
END;
/

PROMPT ==== REPORTE 2: PRODUCTOS MAS VENDIDOS / JOIN GROUP BY HAVING ====
DECLARE
 CURSOR c_top IS
  SELECT p.nombre AS producto,vp.sku,SUM(d.cantidad) AS unidades,
         SUM(d.cantidad*d.precio_unitario) AS ingresos
  FROM detalle_venta d
  JOIN venta v ON v.id_venta=d.id_venta
  JOIN variante_producto vp ON vp.id_variante=d.id_variante
  JOIN producto p ON p.id_producto=vp.id_producto
  WHERE v.estado IN ('PAGADO','ENVIADO','ENTREGADO')
  GROUP BY p.nombre,vp.sku
  HAVING SUM(d.cantidad)>=1
  ORDER BY unidades DESC,ingresos DESC;
 v_pos NUMBER:=0;
BEGIN
 FOR r IN c_top LOOP
  v_pos:=v_pos+1;
  DBMS_OUTPUT.PUT_LINE(v_pos||'. '||r.producto||' ('||r.sku||') unidades='||r.unidades||' ingresos='||r.ingresos);
 END LOOP;
 IF v_pos=0 THEN DBMS_OUTPUT.PUT_LINE('No hay ventas pagadas'); END IF;
END;
/

PROMPT ==== REPORTE 3: COMPRAS POR PROVEEDOR / CURSOR PARAMETRIZADO ====
DECLARE
 CURSOR c_compras(p_proveedor NUMBER) IS
  SELECT c.id_compra,c.fecha_compra,c.estado,c.valor_total,p.nombre
  FROM compra c JOIN proveedor p ON p.id_proveedor=c.id_proveedor
  WHERE c.id_proveedor=p_proveedor
  ORDER BY c.fecha_compra DESC,c.valor_total DESC;
 v_suma NUMBER:=0; v_estado VARCHAR2(60);
BEGIN
 FOR r IN c_compras(1) LOOP
  v_estado:=CASE r.estado WHEN 'APROBADA' THEN 'RECIBIDA' WHEN 'BORRADOR' THEN 'EN PREPARACION' ELSE 'ANULADA' END;
  DBMS_OUTPUT.PUT_LINE(r.nombre||' | compra '||r.id_compra||' | '||v_estado||' | COP '||r.valor_total);
  IF r.estado='APROBADA' THEN v_suma:=v_suma+r.valor_total; END IF;
 END LOOP;
 DBMS_OUTPUT.PUT_LINE('Total de compras aprobadas de este proveedor: COP '||v_suma);
END;
/

PROMPT ==== REPORTE 4: STOCK BAJO / RECORD, TABLE, BULK COLLECT, WHILE ====
DECLARE
 TYPE t_variante IS RECORD (sku variante_producto.sku%TYPE, nombre_producto producto.nombre%TYPE,
  actual variante_producto.stock_actual%TYPE, minimo variante_producto.stock_minimo%TYPE);
 TYPE t_lista IS TABLE OF t_variante INDEX BY PLS_INTEGER;
 v_registros t_lista; v_i PLS_INTEGER:=1;
BEGIN
 SELECT v.sku,p.nombre,v.stock_actual,v.stock_minimo
 BULK COLLECT INTO v_registros
 FROM variante_producto v INNER JOIN producto p ON p.id_producto=v.id_producto
 WHERE v.stock_actual <= v.stock_minimo
 ORDER BY v.stock_actual,v.sku;
 WHILE v_i <= v_registros.COUNT LOOP
  DBMS_OUTPUT.PUT_LINE(v_registros(v_i).sku||' / '||v_registros(v_i).nombre_producto||
   ' => stock: '||v_registros(v_i).actual||' / minimo: '||v_registros(v_i).minimo);
  v_i:=v_i+1;
 END LOOP;
 IF v_registros.COUNT=0 THEN DBMS_OUTPUT.PUT_LINE('No se detectaron variantes con bajo stock'); END IF;
END;
/

PROMPT ==== REPORTE 5: RESUMEN DE PAGOS / CURSOR EXPLICITO Y LOOP/FETCH ====
DECLARE
 CURSOR c_pagos IS
  SELECT estado,COUNT(*) AS cantidad,NVL(SUM(monto),0) AS total
  FROM pago WHERE fecha_pago >= TRUNC(SYSDATE)-365
  GROUP BY estado ORDER BY total DESC,estado;
 v_r c_pagos%ROWTYPE;
 v_suma NUMBER:=0;
BEGIN
 OPEN c_pagos;
 LOOP
  FETCH c_pagos INTO v_r;
  EXIT WHEN c_pagos%NOTFOUND;
  DBMS_OUTPUT.PUT_LINE('Estado: '||v_r.estado||' / pagos='||v_r.cantidad||' / COP '||v_r.total);
  IF v_r.estado='APROBADO' THEN v_suma:=v_suma+v_r.total; END IF;
 END LOOP;
 CLOSE c_pagos;
 DBMS_OUTPUT.PUT_LINE('Total aprobado: COP '||v_suma);
EXCEPTION WHEN OTHERS THEN
 IF c_pagos%ISOPEN THEN CLOSE c_pagos; END IF;
 RAISE;
END;
/


-- ====================================================================
-- 5. DICCIONARIO DE DATOS Y JUSTIFICACION DE INDICES
-- ====================================================================

-- DICCIONARIO #1: Tablas de nuestro esquema.
SELECT table_name,num_rows FROM user_tables WHERE table_name IN
('USUARIO','CLIENTE','EMPLEADO','VENDEDOR','ADMINISTRADOR','CATEGORIA','PRODUCTO','VARIANTE_PRODUCTO','PROVEEDOR','SUMINISTRO','COMPRA','DETALLE_COMPRA','VENTA','DETALLE_VENTA','PAGO','MOVIMIENTO_INVENTARIO','ALERTA_REABASTECIMIENTO') ORDER BY table_name;
-- DICCIONARIO #2: Procedimientos / funciones de paquetes.
SELECT object_name,procedure_name,object_type FROM user_procedures
WHERE object_name LIKE 'PKG_%' ORDER BY object_name,procedure_name;
-- Complementarias: TRIGGERS, vistas, secuencias, indices.
SELECT trigger_name,status,table_name FROM user_triggers WHERE trigger_name LIKE 'TRG_%' ORDER BY trigger_name;
SELECT view_name FROM user_views WHERE view_name='VW_RESUMEN_VENTAS';
SELECT sequence_name FROM user_sequences WHERE sequence_name LIKE 'SEQ_%';
SELECT index_name,table_name,uniqueness FROM user_indexes WHERE index_name LIKE 'IX_%' ORDER BY index_name;
-- JUSTIFICACION: IX_VENTA_CLIENTE_FECHA acelera historial por cliente y fecha;
-- IX_MOV_VAR_FECHA acelera kardex por variante/periodo;
-- IX_PRODUCTO_CATEGORIA facilita filtros de catalogo;
-- IX_DETCOMPRA_VARIANTE y IX_PAGO_VENTA_ESTADO agilizan reportes y joins.


-- ====================================================================
-- 6. VERIFICACION FINAL
-- ====================================================================

PROMPT === VERIFICACION FINAL DE OBJETOS INVALIDOS ===
SELECT object_name, object_type, status FROM user_objects
WHERE object_type IN ('PACKAGE','PACKAGE BODY','TRIGGER','VIEW') AND status <> 'VALID'
ORDER BY object_type, object_name;
PROMPT === ERRORES DE COMPILACION ===
SELECT name, type, line, text FROM user_errors ORDER BY name, type, sequence;


PROMPT === RESUMEN DE INSTALACION HIDEFIT ===
SELECT object_type, status, COUNT(*) AS cantidad
FROM user_objects
WHERE object_type IN ('TABLE','PACKAGE','PACKAGE BODY','TRIGGER','VIEW','SEQUENCE','INDEX')
GROUP BY object_type,status
ORDER BY object_type,status;

PROMPT === RECUENTO DE REGISTROS DEMOSTRATIVOS ===
SELECT 'USUARIO' tabla,COUNT(*) total FROM usuario
UNION ALL SELECT 'ADMINISTRADOR_PRODUCTO',COUNT(*) FROM administrador_producto
UNION ALL SELECT 'CATEGORIA',COUNT(*) FROM categoria
UNION ALL SELECT 'PRODUCTO',COUNT(*) FROM producto
UNION ALL SELECT 'VARIANTE_PRODUCTO',COUNT(*) FROM variante_producto
UNION ALL SELECT 'PROVEEDOR',COUNT(*) FROM proveedor
UNION ALL SELECT 'COMPRA',COUNT(*) FROM compra
UNION ALL SELECT 'VENTA',COUNT(*) FROM venta
UNION ALL SELECT 'PAGO',COUNT(*) FROM pago;

PROMPT === LISTADO DE OBJETOS INVALIDOS (DEBE ESTAR VACIO) ===
SELECT object_name,object_type,status
FROM user_objects
WHERE status <> 'VALID'
ORDER BY object_type,object_name;
PROMPT === VERIFICACION FINAL DE PAQUETE CHECKOUT ===
SELECT object_name,object_type,status
FROM user_objects
WHERE object_name='PKG_APP_CHECKOUT'
ORDER BY object_type;

PROMPT === FIN DATOS.sql ===
