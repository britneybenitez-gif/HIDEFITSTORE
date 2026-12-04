-- Ejecutar F5 como HIDEFIT, en sesion NUEVA sin cambios pendientes.
-- Fixtures autocontenidos: no dependen de IDs ni de stock de los datos existentes.
-- No deja registros de prueba. Las secuencias pueden avanzar aunque haya rollback.
SET DEFINE OFF
SET SERVEROUTPUT ON SIZE UNLIMITED
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK
DECLARE
 v_cliente NUMBER; v_otro NUMBER; v_compra NUMBER; v_venta NUMBER; v_venta2 NUMBER;
 v_pago NUMBER; v_pago2 NUMBER; v_proveedor NUMBER; v_categoria NUMBER; v_producto NUMBER;
 v_variante NUMBER; v_n NUMBER; v_total NUMBER; v_estado VARCHAR2(20);
 v_rc SYS_REFCURSOR; v_nombre VARCHAR2(130); v_unidades NUMBER; v_valor NUMBER;
 v_sufijo VARCHAR2(12):=SUBSTR(RAWTOHEX(SYS_GUID()),1,12);
 v_correo VARCHAR2(150):='qa-final-'||v_sufijo||'@hidefit.test';
 -- Hash de laboratorio de DATOS.sql, solo para el fixture que sera revertido.
 v_hash CONSTANT VARCHAR2(100):='$2y$10$pYode8vfuRh4FtFM5Sdh6ODipvfuqDxocnei86vvSgDRoVwcLZShC';
 PROCEDURE verificar(p_ok BOOLEAN,p_msg VARCHAR2) IS
 BEGIN IF p_ok IS NULL OR NOT p_ok THEN RAISE_APPLICATION_ERROR(-20601,p_msg); END IF; END;
BEGIN
 SAVEPOINT hf_inicio;
 verificar(USER='HIDEFIT','Ejecute como HIDEFIT');
 -- 1. REGISTRO: usuario y especializacion cliente; rechazo duplicado; rollback.
 SAVEPOINT hf_registro;
 pkg_usuario.registrar_cliente('Prueba','Final','3000000000','Cauca',v_correo,v_hash,v_cliente);
 SELECT COUNT(*) INTO v_n FROM usuario u JOIN cliente c ON c.id_usuario=u.id_usuario WHERE u.id_usuario=v_cliente;
 verificar(v_n=1,'Registro no creo ambas filas');
 BEGIN
  pkg_usuario.registrar_cliente('Duplicado','Final',NULL,NULL,v_correo,v_hash,v_otro);
  RAISE_APPLICATION_ERROR(-20602,'Se esperaba rechazo de correo duplicado');
 EXCEPTION WHEN OTHERS THEN IF SQLCODE<>-20302 THEN RAISE; END IF; END;
 ROLLBACK TO hf_registro;
 SELECT COUNT(*) INTO v_n FROM usuario WHERE correo=v_correo;
 verificar(v_n=0,'Rollback no elimino usuario');
 SELECT COUNT(*) INTO v_n FROM cliente WHERE id_usuario=v_cliente;
 verificar(v_n=0,'Rollback no elimino cliente');
 DBMS_OUTPUT.PUT_LINE('OK 1 - Registro de cliente, rechazo y rollback');
 -- Datos temporales para las otras pruebas.
 pkg_usuario.registrar_cliente('Prueba','Final',NULL,'Cauca',v_correo,v_hash,v_cliente);
 pkg_categoria.crear('QA-'||v_sufijo,'Temporal',v_categoria);
 pkg_producto.crear('QA-'||v_sufijo,'Producto temporal',v_categoria,'HideFit',1000,'Temporal',v_producto);
 pkg_variante.crear(v_producto,'QA-'||v_sufijo,'M','Negro',1000,2,v_variante);
 pkg_proveedor.crear('QA-'||v_sufijo,'Proveedor temporal',NULL,NULL,NULL,v_proveedor);
 pkg_suministro.asociar(v_proveedor,v_variante,500);
 -- 2. COMPRA: aprobar actualiza stock y genera movimiento; rollback.
 SAVEPOINT hf_compra;
 pkg_compra.crear(v_proveedor,v_compra);
 pkg_compra.agregar_detalle(v_compra,v_variante,10,500);
 pkg_compra.aprobar(v_compra);
 SELECT stock_actual INTO v_n FROM variante_producto WHERE id_variante=v_variante;
 verificar(v_n=10,'Stock compra incorrecto');
 verificar(fn_total_compras_proveedor(v_proveedor)=5000,'Funcion proveedor incorrecta');
 SELECT COUNT(*) INTO v_n FROM movimiento_inventario WHERE id_compra=v_compra AND tipo='ENTRADA';
 verificar(v_n=1,'Movimiento compra faltante');
 BEGIN pkg_compra.aprobar(v_compra); RAISE_APPLICATION_ERROR(-20603,'Se esperaba rechazo de doble aprobacion');
 EXCEPTION WHEN OTHERS THEN IF SQLCODE<>-20143 THEN RAISE; END IF; END;
 ROLLBACK TO hf_compra;
 SELECT stock_actual INTO v_n FROM variante_producto WHERE id_variante=v_variante;
 verificar(v_n=0,'Rollback de compra no restauro stock');
 SELECT COUNT(*) INTO v_n FROM compra WHERE id_compra=v_compra;
 verificar(v_n=0,'Rollback de compra no elimino cabecera');
 SELECT COUNT(*) INTO v_n FROM movimiento_inventario WHERE id_compra=v_compra;
 verificar(v_n=0,'Rollback de compra no elimino movimiento');
 DBMS_OUTPUT.PUT_LINE('OK 2 - Compra, movimiento, funcion proveedor y rollback');
 -- Reponer 10 unidades de prueba mediante compra real.
 pkg_compra.crear(v_proveedor,v_compra);
 pkg_compra.agregar_detalle(v_compra,v_variante,10,500);
 pkg_compra.aprobar(v_compra);
 -- 3. CARRITO: al fallar la primera linea, no queda cabecera vacia.
 BEGIN
  pkg_app_final.agregar_carrito(v_cliente,v_variante,11);
  RAISE_APPLICATION_ERROR(-20604,'Se esperaba stock insuficiente');
 EXCEPTION WHEN OTHERS THEN IF SQLCODE<>-20406 THEN RAISE; END IF; END;
 SELECT COUNT(*) INTO v_n FROM venta WHERE id_cliente=v_cliente;
 verificar(v_n=0,'Carrito fallido dejo cabecera');
 pkg_app_final.agregar_carrito(v_cliente,v_variante,1);
 pkg_app_final.agregar_carrito(v_cliente,v_variante,1);
 SELECT id_venta,total_venta INTO v_venta,v_total FROM venta WHERE id_cliente=v_cliente;
 verificar(v_total=2000,'Total carrito incorrecto');
 SELECT COUNT(*) INTO v_n FROM detalle_venta WHERE id_venta=v_venta AND cantidad=2;
 verificar(v_n=1,'No se acumularon las dos unidades');
 verificar(fn_validar_stock_venta(v_venta)=1,'Funcion stock incorrecta');
 DBMS_OUTPUT.PUT_LINE('OK 3 - Carrito atomico, total y funcion stock');
 -- 4. PAGO: aprobacion, salida, dos funciones y reportes web.
 pkg_app_checkout.confirmar_envio(v_venta,v_cliente,'Direccion de prueba 123');
 pkg_app_checkout.solicitar_pago(v_venta,v_cliente,'EFECTIVO',v_pago);
 SAVEPOINT hf_pago;
 pkg_app_checkout.aprobar_pago(v_pago);
 SELECT estado INTO v_estado FROM venta WHERE id_venta=v_venta;
 verificar(v_estado='PAGADO','Venta no pagada');
 verificar(fn_total_pagado_venta(v_venta)=2000,'Funcion pago incorrecta');
 verificar(fn_total_compras_cliente(v_cliente)=2000,'Funcion cliente incorrecta');
 SELECT stock_actual INTO v_n FROM variante_producto WHERE id_variante=v_variante;
 verificar(v_n=8,'Stock pago incorrecto');
 pkg_app_reportes.por_categoria(v_cliente,0,v_rc);
 FETCH v_rc INTO v_nombre,v_unidades,v_valor;
 verificar(v_rc%FOUND AND v_nombre='QA-'||v_sufijo AND v_unidades=2 AND v_valor=2000,'Reporte categoria incorrecto');
 FETCH v_rc INTO v_nombre,v_unidades,v_valor; verificar(v_rc%NOTFOUND,'Reporte categoria contiene filas ajenas'); CLOSE v_rc;
 pkg_app_reportes.por_producto(v_cliente,0,v_rc);
 FETCH v_rc INTO v_nombre,v_unidades,v_valor;
 verificar(v_rc%FOUND AND v_nombre='Producto temporal' AND v_unidades=2 AND v_valor=2000,'Reporte producto incorrecto');
 FETCH v_rc INTO v_nombre,v_unidades,v_valor; verificar(v_rc%NOTFOUND,'Reporte producto contiene filas ajenas'); CLOSE v_rc;
 ROLLBACK TO hf_pago;
 SELECT estado INTO v_estado FROM pago WHERE id_pago=v_pago;
 verificar(v_estado='PENDIENTE','Rollback no restauro pago');
 SELECT stock_actual INTO v_n FROM variante_producto WHERE id_variante=v_variante;
 verificar(v_n=10,'Rollback no restauro stock del pago');
 -- Otro pedido consume todo el stock antes de aprobar el primero.
 pkg_app_final.agregar_carrito(v_cliente,v_variante,10);
 SELECT id_venta INTO v_venta2 FROM venta WHERE id_cliente=v_cliente AND estado='EN_CARRITO';
 pkg_app_checkout.confirmar_envio(v_venta2,v_cliente,'Direccion de prueba 123');
 pkg_app_checkout.solicitar_pago(v_venta2,v_cliente,'EFECTIVO',v_pago2);
 pkg_app_checkout.aprobar_pago(v_pago2);
 verificar(fn_validar_stock_venta(v_venta)=0,'Funcion stock no detecta agotamiento');
 SAVEPOINT hf_pago_fallido;
 BEGIN
  pkg_app_checkout.aprobar_pago(v_pago);
  RAISE_APPLICATION_ERROR(-20605,'Se esperaba stock insuficiente al aprobar');
 EXCEPTION WHEN OTHERS THEN
  IF SQLCODE<>-20016 THEN RAISE; END IF;
  ROLLBACK TO hf_pago_fallido;
 END;
 SELECT estado INTO v_estado FROM pago WHERE id_pago=v_pago;
 verificar(v_estado='PENDIENTE','Pago fallido no revertido');
 SELECT estado INTO v_estado FROM venta WHERE id_venta=v_venta;
 verificar(v_estado='PENDIENTE_PAGO','Venta fallida no revertida');
 SELECT COUNT(*) INTO v_n FROM movimiento_inventario WHERE id_venta=v_venta;
 verificar(v_n=0,'Pago fallido dejo movimientos');
 verificar(fn_total_pagado_venta(v_venta)=0,'Pago fallido quedo abonado');
 DBMS_OUTPUT.PUT_LINE('OK 4 - Pago, inventario, funciones, reportes y rollback por stock');
 ROLLBACK TO hf_inicio;
 DBMS_OUTPUT.PUT_LINE('FIN: cuatro procesos comprobados; datos temporales revertidos');
EXCEPTION WHEN OTHERS THEN
 ROLLBACK TO hf_inicio;
 DBMS_OUTPUT.PUT_LINE('FALLO: '||SQLERRM);
 RAISE;
END;
/
WHENEVER SQLERROR CONTINUE NONE
