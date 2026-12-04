-- ============================================================================
-- HIDEFIT - DDL.sql
-- PROYECTO LABORATORIO DE BASES DE DATOS II - ORACLE 18c+
-- ============================================================================
-- Contiene la reconstruccion COMPLETA de los objetos del esquema HIDEFIT:
-- 18 tablas, PK/FK/CHECK/UNIQUE, indices, secuencias, triggers, vista,
-- paquetes CRUD, servicios MVC JDBC y PKG_APP_CHECKOUT.
--
-- ATENCION: INSTALACION DESTRUCTIVA. Borra las tablas y datos anteriores.
-- Ejecute UNICAMENTE sobre un esquema de laboratorio que quiera reiniciar.
-- Para conservar la base existente, NO ejecute este instalador.
--
-- ORDEN: 1) Ejecutar DDL.sql con F5, 2) comprobar errores,
--        3) Ejecutar DATOS.sql con F5, usando la MISMA conexion HIDEFIT/XEPDB1.
-- No incluye INSERT de datos de demostracion.
-- ============================================================================
SET DEFINE OFF;
SET SERVEROUTPUT ON SIZE UNLIMITED;
SET SQLBLANKLINES ON;
PROMPT === HIDEFIT / DDL.sql / INICIO ===

-- HIDEFIT / DDL.sql (Oracle 18c o superior)
-- Ejecutar F5 como usuario HIDEFIT en una base de datos de LABORATORIO.
-- ADVERTENCIA: elimina y recrea todas las tablas HideFit, con sus datos.
-- Este archivo es autonomo para los objetos; ejecutar DATOS.sql despues para registros iniciales.
SET DEFINE OFF;
SET SERVEROUTPUT ON SIZE UNLIMITED;
SET SQLBLANKLINES ON;
PROMPT === LIMPIEZA DE OBJETOS HIDEFIT ===
DECLARE
 PROCEDURE dropear(p_ddl VARCHAR2) IS
 BEGIN
  EXECUTE IMMEDIATE p_ddl;
 EXCEPTION WHEN OTHERS THEN
  IF SQLCODE NOT IN (-942,-2289,-4043) THEN RAISE; END IF;
 END;
BEGIN
 dropear('DROP PACKAGE PKG_APP_FINAL');
 dropear('DROP PACKAGE PKG_APP_REPORTES');
 dropear('DROP FUNCTION FN_TOTAL_COMPRAS_CLIENTE');
 dropear('DROP FUNCTION FN_TOTAL_COMPRAS_PROVEEDOR');
 dropear('DROP FUNCTION FN_VALIDAR_STOCK_VENTA');
 dropear('DROP FUNCTION FN_TOTAL_PAGADO_VENTA');
 dropear('DROP PACKAGE PKG_APP_CHECKOUT');
 dropear('DROP PACKAGE PKG_APP_SEGURIDAD');
 dropear('DROP PACKAGE PKG_APP_CONSULTAS');
 dropear('DROP PACKAGE PKG_USUARIO');
 dropear('DROP PACKAGE PKG_CATEGORIA');
 dropear('DROP PACKAGE PKG_SUMINISTRO');
 dropear('DROP PACKAGE PKG_PRODUCTO');
 dropear('DROP PACKAGE PKG_PROVEEDOR');
 dropear('DROP PACKAGE PKG_VARIANTE');
 dropear('DROP PACKAGE PKG_COMPRA');
 dropear('DROP PACKAGE PKG_VENTA');
 dropear('DROP VIEW VW_RESUMEN_VENTAS');
 dropear('DROP TABLE ADMINISTRADOR_PRODUCTO CASCADE CONSTRAINTS PURGE');
 dropear('DROP TABLE ALERTA_REABASTECIMIENTO CASCADE CONSTRAINTS PURGE');
 dropear('DROP TABLE MOVIMIENTO_INVENTARIO CASCADE CONSTRAINTS PURGE');
 dropear('DROP TABLE PAGO CASCADE CONSTRAINTS PURGE');
 dropear('DROP TABLE DETALLE_VENTA CASCADE CONSTRAINTS PURGE');
 dropear('DROP TABLE VENTA CASCADE CONSTRAINTS PURGE');
 dropear('DROP TABLE DETALLE_COMPRA CASCADE CONSTRAINTS PURGE');
 dropear('DROP TABLE COMPRA CASCADE CONSTRAINTS PURGE');
 dropear('DROP TABLE SUMINISTRO CASCADE CONSTRAINTS PURGE');
 dropear('DROP TABLE PROVEEDOR CASCADE CONSTRAINTS PURGE');
 dropear('DROP TABLE VARIANTE_PRODUCTO CASCADE CONSTRAINTS PURGE');
 dropear('DROP TABLE PRODUCTO CASCADE CONSTRAINTS PURGE');
 dropear('DROP TABLE CATEGORIA CASCADE CONSTRAINTS PURGE');
 dropear('DROP TABLE ADMINISTRADOR CASCADE CONSTRAINTS PURGE');
 dropear('DROP TABLE VENDEDOR CASCADE CONSTRAINTS PURGE');
 dropear('DROP TABLE EMPLEADO CASCADE CONSTRAINTS PURGE');
 dropear('DROP TABLE CLIENTE CASCADE CONSTRAINTS PURGE');
 dropear('DROP TABLE USUARIO CASCADE CONSTRAINTS PURGE');
 dropear('DROP SEQUENCE SEQ_USUARIO');
 dropear('DROP SEQUENCE SEQ_CATEGORIA');
 dropear('DROP SEQUENCE SEQ_PRODUCTO');
 dropear('DROP SEQUENCE SEQ_VARIANTE');
 dropear('DROP SEQUENCE SEQ_PROVEEDOR');
 dropear('DROP SEQUENCE SEQ_COMPRA');
 dropear('DROP SEQUENCE SEQ_VENTA');
 dropear('DROP SEQUENCE SEQ_PAGO');
 dropear('DROP SEQUENCE SEQ_MOVIMIENTO');
 dropear('DROP SEQUENCE SEQ_ALERTA');
END;
/


PROMPT === 01_BD/00_tablas.sql ===

-- HIDEFIT / MODELO FISICO ORACLE 18c+
-- Ejecutar con F5 (Run Script) en SQL Developer o SQLcl/SQL*Plus.
-- Decisiones: baja logica para productos/proveedores; stock solo cambia con movimientos.

CREATE TABLE usuario (
 id_usuario NUMBER(10) CONSTRAINT pk_usuario PRIMARY KEY,
 nombres VARCHAR2(80) NOT NULL,
 apellidos VARCHAR2(80) NOT NULL,
 telefono VARCHAR2(25), direccion VARCHAR2(180),
 correo VARCHAR2(150) NOT NULL,
 password_hash VARCHAR2(100) NOT NULL,
 estado VARCHAR2(12) DEFAULT 'ACTIVO' NOT NULL,
 fecha_registro DATE DEFAULT SYSDATE NOT NULL,
 CONSTRAINT uq_usuario_correo UNIQUE (correo),
 CONSTRAINT ck_usuario_estado CHECK (estado IN ('ACTIVO','INACTIVO'))
);
CREATE TABLE cliente (
 id_usuario NUMBER(10) CONSTRAINT pk_cliente PRIMARY KEY,
 fecha_cliente DATE DEFAULT SYSDATE NOT NULL,
 CONSTRAINT fk_cliente_usuario FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario)
);
CREATE TABLE empleado (
 id_usuario NUMBER(10) CONSTRAINT pk_empleado PRIMARY KEY,
 fecha_contratacion DATE NOT NULL,
 salario_base NUMBER(12,2) NOT NULL,
 CONSTRAINT ck_emp_salario CHECK (salario_base >= 0),
 CONSTRAINT fk_empleado_usuario FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario)
);
CREATE TABLE vendedor (
 id_usuario NUMBER(10) CONSTRAINT pk_vendedor PRIMARY KEY,
 comision_ventas NUMBER(5,2) DEFAULT 0 NOT NULL,
 CONSTRAINT ck_vend_comision CHECK (comision_ventas BETWEEN 0 AND 100),
 CONSTRAINT fk_vendedor_empleado FOREIGN KEY (id_usuario) REFERENCES empleado(id_usuario)
);
CREATE TABLE administrador (
 id_usuario NUMBER(10) CONSTRAINT pk_administrador PRIMARY KEY,
 nivel_permisos NUMBER(2) DEFAULT 1 NOT NULL,
 CONSTRAINT ck_admin_nivel CHECK (nivel_permisos BETWEEN 1 AND 9),
 CONSTRAINT fk_admin_empleado FOREIGN KEY (id_usuario) REFERENCES empleado(id_usuario)
);
CREATE TABLE categoria (
 id_categoria NUMBER(10) CONSTRAINT pk_categoria PRIMARY KEY,
 nombre_categoria VARCHAR2(90) NOT NULL,
 descripcion VARCHAR2(300),
 CONSTRAINT uq_categoria_nombre UNIQUE (nombre_categoria)
);
CREATE TABLE producto (
 id_producto NUMBER(10) CONSTRAINT pk_producto PRIMARY KEY,
 id_categoria NUMBER(10) NOT NULL,
 codigo_producto VARCHAR2(40) NOT NULL,
 nombre VARCHAR2(130) NOT NULL,
 descripcion VARCHAR2(500), marca VARCHAR2(90),
 precio_base NUMBER(12,2) NOT NULL,
 estado VARCHAR2(12) DEFAULT 'ACTIVO' NOT NULL,
 CONSTRAINT uq_producto_codigo UNIQUE (codigo_producto),
 CONSTRAINT ck_producto_precio CHECK (precio_base >= 0),
 CONSTRAINT ck_producto_estado CHECK (estado IN ('ACTIVO','INACTIVO')),
 CONSTRAINT fk_producto_categoria FOREIGN KEY (id_categoria) REFERENCES categoria(id_categoria)
);
-- Relacion M:N conceptual GESTIONA: ADMINISTRADOR -- PRODUCTO.
-- No modifica la generalizacion ni las cardinalidades del modelo EER.
CREATE TABLE administrador_producto (
  id_administrador NUMBER(10) NOT NULL,
  id_producto NUMBER(10) NOT NULL,
  CONSTRAINT pk_administrador_producto PRIMARY KEY (id_administrador, id_producto),
  CONSTRAINT fk_admpr_administrador FOREIGN KEY (id_administrador)
    REFERENCES administrador(id_usuario),
  CONSTRAINT fk_admpr_producto FOREIGN KEY (id_producto)
    REFERENCES producto(id_producto)
);

CREATE TABLE variante_producto (
 id_variante NUMBER(10) CONSTRAINT pk_variante PRIMARY KEY,
 id_producto NUMBER(10) NOT NULL,
 sku VARCHAR2(55) NOT NULL,
 talla VARCHAR2(30) NOT NULL,
 color VARCHAR2(60) NOT NULL,
 precio NUMBER(12,2) NOT NULL,
 stock_actual NUMBER(10) DEFAULT 0 NOT NULL,
 stock_minimo NUMBER(10) DEFAULT 5 NOT NULL,
 estado VARCHAR2(12) DEFAULT 'ACTIVO' NOT NULL,
 CONSTRAINT uq_variante_sku UNIQUE (sku),
 CONSTRAINT ck_variante_precio CHECK (precio >= 0),
 CONSTRAINT ck_variante_stock CHECK (stock_actual >= 0 AND stock_minimo >= 0),
 CONSTRAINT ck_variante_estado CHECK (estado IN ('ACTIVO','INACTIVO')),
 CONSTRAINT fk_variante_producto FOREIGN KEY (id_producto) REFERENCES producto(id_producto)
);
CREATE TABLE proveedor (
 id_proveedor NUMBER(10) CONSTRAINT pk_proveedor PRIMARY KEY,
 nit VARCHAR2(30) NOT NULL,
 nombre VARCHAR2(130) NOT NULL,
 telefono VARCHAR2(25), correo VARCHAR2(150), direccion VARCHAR2(180),
 estado VARCHAR2(12) DEFAULT 'ACTIVO' NOT NULL,
 CONSTRAINT uq_proveedor_nit UNIQUE (nit),
 CONSTRAINT ck_proveedor_estado CHECK (estado IN ('ACTIVO','INACTIVO'))
);
-- Resolucion de M:N PROVEEDOR -- VARIANTE_PRODUCTO.
CREATE TABLE suministro (
 id_proveedor NUMBER(10) NOT NULL,
 id_variante NUMBER(10) NOT NULL,
 costo_referencial NUMBER(12,2),
 CONSTRAINT pk_suministro PRIMARY KEY (id_proveedor,id_variante),
 CONSTRAINT ck_sumin_costo CHECK (costo_referencial >= 0),
 CONSTRAINT fk_sumin_proveedor FOREIGN KEY (id_proveedor) REFERENCES proveedor(id_proveedor),
 CONSTRAINT fk_sumin_variante FOREIGN KEY (id_variante) REFERENCES variante_producto(id_variante)
);
CREATE TABLE compra (
 id_compra NUMBER(10) CONSTRAINT pk_compra PRIMARY KEY,
 id_proveedor NUMBER(10) NOT NULL,
 fecha_compra DATE DEFAULT SYSDATE NOT NULL,
 estado VARCHAR2(12) DEFAULT 'BORRADOR' NOT NULL,
 valor_total NUMBER(14,2) DEFAULT 0 NOT NULL,
 CONSTRAINT uq_compra_prov UNIQUE (id_compra,id_proveedor),
 CONSTRAINT ck_compra_estado CHECK (estado IN ('BORRADOR','APROBADA','CANCELADA')),
 CONSTRAINT ck_compra_total CHECK (valor_total >= 0),
 CONSTRAINT fk_compra_proveedor FOREIGN KEY (id_proveedor) REFERENCES proveedor(id_proveedor)
);
-- Entidad debil: PK = (id_compra,num_linea).
-- La FK compuesta asegura que la variante sea suministrada por el proveedor de la compra.
CREATE TABLE detalle_compra (
 id_compra NUMBER(10) NOT NULL, num_linea NUMBER(5) NOT NULL,
 id_proveedor NUMBER(10) NOT NULL, id_variante NUMBER(10) NOT NULL,
 cantidad NUMBER(10) NOT NULL, precio_compra NUMBER(12,2) NOT NULL,
 CONSTRAINT pk_detalle_compra PRIMARY KEY (id_compra,num_linea),
 CONSTRAINT uq_detalle_compra_var UNIQUE (id_compra,id_variante),
 CONSTRAINT ck_det_compra_cant CHECK (cantidad > 0),
 CONSTRAINT ck_det_compra_precio CHECK (precio_compra >= 0),
 CONSTRAINT fk_det_compra_compra FOREIGN KEY (id_compra,id_proveedor) REFERENCES compra(id_compra,id_proveedor),
 CONSTRAINT fk_det_compra_sumin FOREIGN KEY (id_proveedor,id_variante) REFERENCES suministro(id_proveedor,id_variante)
);
CREATE TABLE venta (
 id_venta NUMBER(10) CONSTRAINT pk_venta PRIMARY KEY,
 id_cliente NUMBER(10) NOT NULL,
 id_vendedor NUMBER(10),
 fecha_venta DATE DEFAULT SYSDATE NOT NULL,
 direccion_envio VARCHAR2(180),
 estado VARCHAR2(20) DEFAULT 'EN_CARRITO' NOT NULL,
 total_venta NUMBER(14,2) DEFAULT 0 NOT NULL,
 CONSTRAINT ck_venta_estado CHECK (estado IN ('EN_CARRITO','PENDIENTE_PAGO','PAGADO','ENVIADO','ENTREGADO','CANCELADO')),
 CONSTRAINT ck_venta_total CHECK (total_venta >= 0),
 CONSTRAINT fk_venta_cliente FOREIGN KEY (id_cliente) REFERENCES cliente(id_usuario),
 CONSTRAINT fk_venta_vendedor FOREIGN KEY (id_vendedor) REFERENCES vendedor(id_usuario)
);
-- Entidad debil / resolucion de M:N VENTA -- VARIANTE_PRODUCTO.
CREATE TABLE detalle_venta (
 id_venta NUMBER(10) NOT NULL, num_linea NUMBER(5) NOT NULL,
 id_variante NUMBER(10) NOT NULL,
 cantidad NUMBER(10) NOT NULL,
 precio_unitario NUMBER(12,2) NOT NULL,
 subtotal NUMBER(14,2) GENERATED ALWAYS AS (cantidad * precio_unitario) VIRTUAL,
 CONSTRAINT pk_detalle_venta PRIMARY KEY (id_venta,num_linea),
 CONSTRAINT uq_det_venta_variante UNIQUE (id_venta,id_variante),
 CONSTRAINT ck_det_venta_cant CHECK (cantidad > 0),
 CONSTRAINT ck_det_venta_precio CHECK (precio_unitario >= 0),
 CONSTRAINT fk_det_venta_venta FOREIGN KEY (id_venta) REFERENCES venta(id_venta),
 CONSTRAINT fk_det_venta_var FOREIGN KEY (id_variante) REFERENCES variante_producto(id_variante)
);
CREATE TABLE pago (
 id_pago NUMBER(10) CONSTRAINT pk_pago PRIMARY KEY,
 id_venta NUMBER(10) NOT NULL,
 fecha_pago DATE DEFAULT SYSDATE NOT NULL,
 monto NUMBER(14,2) NOT NULL,
 metodo VARCHAR2(25) NOT NULL,
 estado VARCHAR2(12) DEFAULT 'PENDIENTE' NOT NULL,
 referencia VARCHAR2(90),
 CONSTRAINT ck_pago_monto CHECK (monto > 0),
 CONSTRAINT ck_pago_estado CHECK (estado IN ('PENDIENTE','APROBADO','RECHAZADO')),
 CONSTRAINT ck_pago_metodo CHECK (metodo IN ('TRANSFERENCIA','TARJETA','EFECTIVO')),
 CONSTRAINT fk_pago_venta FOREIGN KEY (id_venta) REFERENCES venta(id_venta)
);
CREATE TABLE movimiento_inventario (
 id_movimiento NUMBER(10) CONSTRAINT pk_movimiento PRIMARY KEY,
 id_variante NUMBER(10) NOT NULL,
 id_compra NUMBER(10), id_venta NUMBER(10),
 fecha_hora TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
 tipo VARCHAR2(10) NOT NULL,
 cantidad NUMBER(10) NOT NULL,
 motivo VARCHAR2(200) NOT NULL,
 CONSTRAINT ck_mov_cantidad CHECK (cantidad > 0),
 CONSTRAINT ck_mov_origen_exclusivo CHECK (
    (tipo = 'ENTRADA' AND id_compra IS NOT NULL AND id_venta IS NULL) OR
    (tipo = 'SALIDA' AND id_venta IS NOT NULL AND id_compra IS NULL)
 ),
 CONSTRAINT fk_mov_var FOREIGN KEY (id_variante) REFERENCES variante_producto(id_variante),
 CONSTRAINT fk_mov_compra FOREIGN KEY (id_compra) REFERENCES compra(id_compra),
 CONSTRAINT fk_mov_venta FOREIGN KEY (id_venta) REFERENCES venta(id_venta)
);
CREATE TABLE alerta_reabastecimiento (
 id_alerta NUMBER(10) CONSTRAINT pk_alerta PRIMARY KEY,
 id_variante NUMBER(10) NOT NULL,
 fecha_alerta DATE DEFAULT SYSDATE NOT NULL,
 estado_alerta VARCHAR2(12) DEFAULT 'PENDIENTE' NOT NULL,
 descripcion VARCHAR2(200),
 CONSTRAINT ck_alerta_estado CHECK (estado_alerta IN ('PENDIENTE','ATENDIDA')),
 CONSTRAINT fk_alerta_variante FOREIGN KEY (id_variante) REFERENCES variante_producto(id_variante)
);
-- Indices para FKs y consultas frecuentes (los PK y UNIQUE ya crean sus propios indices).
CREATE INDEX ix_venta_cliente_fecha ON venta(id_cliente,fecha_venta);
CREATE INDEX ix_mov_var_fecha ON movimiento_inventario(id_variante,fecha_hora);
CREATE INDEX ix_producto_categoria ON producto(id_categoria);
-- Para localizar los administradores que gestionan un producto.
CREATE INDEX ix_admpr_producto ON administrador_producto(id_producto);
CREATE INDEX ix_detcompra_variante ON detalle_compra(id_variante);
CREATE INDEX ix_pago_venta_estado ON pago(id_venta,estado);
-- Secuencias (desde 1001 para no chocar con los datos de demostracion).
CREATE SEQUENCE seq_usuario START WITH 1001 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_categoria START WITH 1001 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_producto START WITH 1001 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_variante START WITH 1001 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_proveedor START WITH 1001 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_compra START WITH 1001 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_venta START WITH 1001 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_pago START WITH 1001 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_movimiento START WITH 1001 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_alerta START WITH 1001 INCREMENT BY 1 NOCACHE;


PROMPT === 02_PL_SQL/01_triggers.sql ===

-- TRIGGERS DE REGLAS DE NEGOCIO. Seis triggers demostrables.
CREATE OR REPLACE TRIGGER trg_usuario_correo
BEFORE INSERT OR UPDATE OF correo ON usuario
FOR EACH ROW
BEGIN
 :NEW.correo := LOWER(TRIM(:NEW.correo));
 IF :NEW.correo IS NULL OR INSTR(:NEW.correo,'@') < 2 OR INSTR(:NEW.correo,'.') = 0 THEN
   RAISE_APPLICATION_ERROR(-20011,'Correo electronico con formato invalido');
 END IF;
END;
/
CREATE OR REPLACE TRIGGER trg_producto_descripcion
BEFORE INSERT OR UPDATE OF descripcion ON producto
FOR EACH ROW
BEGIN
 IF TRIM(:NEW.descripcion) IS NULL THEN :NEW.descripcion := 'Sin descripcion registrada'; END IF;
END;
/
CREATE OR REPLACE TRIGGER trg_variante_sku
BEFORE INSERT OR UPDATE OF sku ON variante_producto
FOR EACH ROW
BEGIN
 :NEW.sku := UPPER(TRIM(:NEW.sku));
 IF :NEW.sku IS NULL OR LENGTH(:NEW.sku) < 4 THEN
   RAISE_APPLICATION_ERROR(-20012,'SKU debe tener al menos cuatro caracteres');
 END IF;
END;
/
CREATE OR REPLACE TRIGGER trg_compra_transicion
BEFORE UPDATE OF estado ON compra
FOR EACH ROW
BEGIN
 IF :OLD.estado <> :NEW.estado AND :OLD.estado <> 'BORRADOR' THEN
  RAISE_APPLICATION_ERROR(-20013,'Compra aprobada/cancelada no puede cambiar de estado');
 END IF;
END;
/
CREATE OR REPLACE TRIGGER trg_venta_transicion
BEFORE UPDATE OF estado ON venta
FOR EACH ROW
DECLARE
 v_abonado NUMBER;
BEGIN
 IF :OLD.estado <> :NEW.estado THEN
  IF :NEW.estado='PAGADO' THEN
   SELECT NVL(SUM(monto),0) INTO v_abonado FROM pago
   WHERE id_venta=:NEW.id_venta AND estado='APROBADO';
   IF v_abonado<:NEW.total_venta OR :NEW.total_venta<=0 THEN
    RAISE_APPLICATION_ERROR(-20017,'No puede marcar PAGADO sin cubrir total con pagos aprobados');
   END IF;
  END IF;
  IF NOT (
   (:OLD.estado='EN_CARRITO' AND :NEW.estado IN ('PENDIENTE_PAGO','CANCELADO')) OR
   (:OLD.estado='PENDIENTE_PAGO' AND :NEW.estado IN ('PAGADO','CANCELADO')) OR
   (:OLD.estado='PAGADO' AND :NEW.estado='ENVIADO') OR
   (:OLD.estado='ENVIADO' AND :NEW.estado='ENTREGADO')) THEN
   RAISE_APPLICATION_ERROR(-20014,'Transicion de estado de venta no permitida');
  END IF;
 END IF;
END;
/
CREATE OR REPLACE TRIGGER trg_pago_validar
BEFORE INSERT OR UPDATE OF metodo,monto,estado ON pago
FOR EACH ROW
BEGIN
 :NEW.metodo := UPPER(TRIM(:NEW.metodo));
 IF :NEW.monto <= 0 OR :NEW.monto <> ROUND(:NEW.monto,2) THEN
   RAISE_APPLICATION_ERROR(-20015,'Monto de pago invalido; maximo 2 decimales');
 END IF;
END;
/
-- El origen del movimiento se valida con CHECK (compra XOR venta).
-- Inserciones de movimientos son responsabilidad de los paquetes, no de clientes.
CREATE OR REPLACE TRIGGER trg_movimiento_stock
AFTER INSERT ON movimiento_inventario
FOR EACH ROW
DECLARE
 v_stock NUMBER;
 v_minimo NUMBER;
 v_pendientes NUMBER;
BEGIN
 IF :NEW.tipo='ENTRADA' THEN
  UPDATE variante_producto SET stock_actual=stock_actual+:NEW.cantidad
  WHERE id_variante=:NEW.id_variante;
 ELSE
  UPDATE variante_producto SET stock_actual=stock_actual-:NEW.cantidad
  WHERE id_variante=:NEW.id_variante AND stock_actual>=:NEW.cantidad;
  IF SQL%ROWCOUNT = 0 THEN
   RAISE_APPLICATION_ERROR(-20016,'Stock insuficiente para salida de inventario');
  END IF;
 END IF;
 SELECT stock_actual,stock_minimo INTO v_stock,v_minimo
 FROM variante_producto WHERE id_variante=:NEW.id_variante;
 SELECT COUNT(*) INTO v_pendientes FROM alerta_reabastecimiento
 WHERE id_variante=:NEW.id_variante AND estado_alerta='PENDIENTE';
 IF v_stock <= v_minimo AND v_pendientes = 0 THEN
   INSERT INTO alerta_reabastecimiento(id_alerta,id_variante,fecha_alerta,estado_alerta,descripcion)
   VALUES(seq_alerta.NEXTVAL,:NEW.id_variante,SYSDATE,'PENDIENTE','Existencias iguales o inferiores al minimo');
 ELSIF v_stock > v_minimo AND v_pendientes > 0 THEN
   UPDATE alerta_reabastecimiento SET estado_alerta='ATENDIDA'
   WHERE id_variante=:NEW.id_variante AND estado_alerta='PENDIENTE';
 END IF;
END;
/


PROMPT === 02_PL_SQL/02_vista.sql ===

-- Vista para reportes, JOIN y GROUP BY con totales reales de ventas.
CREATE OR REPLACE VIEW vw_resumen_ventas AS
SELECT v.id_venta,v.fecha_venta,v.estado,v.id_cliente,
       u.nombres||' '||u.apellidos AS cliente,
       v.total_venta,
       COUNT(DISTINCT d.num_linea) AS lineas,
       NVL(SUM(d.cantidad),0) AS unidades,
       NVL((SELECT SUM(p.monto) FROM pago p WHERE p.id_venta=v.id_venta AND p.estado='APROBADO'),0) AS total_pagado
FROM venta v JOIN cliente c ON c.id_usuario=v.id_cliente
JOIN usuario u ON u.id_usuario=c.id_usuario
LEFT JOIN detalle_venta d ON d.id_venta=v.id_venta
GROUP BY v.id_venta,v.fecha_venta,v.estado,v.id_cliente,u.nombres,u.apellidos,v.total_venta;


PROMPT === 02_PL_SQL/03_paquetes_crud.sql ===

-- HIDEFIT: CINCO PAQUETES PL/SQL CON OPERACIONES CRUD.
-- No hay COMMIT dentro de paquetes: la aplicacion controla la transaccion completa.

CREATE OR REPLACE PACKAGE pkg_producto AS
 PROCEDURE crear(p_codigo IN VARCHAR2,p_nombre IN VARCHAR2,p_categoria IN NUMBER,p_marca IN VARCHAR2,p_precio IN NUMBER,p_descripcion IN VARCHAR2,p_id OUT NUMBER);
 PROCEDURE actualizar(p_id IN NUMBER,p_nombre IN VARCHAR2,p_categoria IN NUMBER,p_marca IN VARCHAR2,p_precio IN NUMBER,p_descripcion IN VARCHAR2);
 PROCEDURE consultar(p_id IN NUMBER,p_resultado OUT SYS_REFCURSOR);
 PROCEDURE listar(p_resultado OUT SYS_REFCURSOR);
 PROCEDURE desactivar(p_id IN NUMBER);
 PROCEDURE eliminar(p_id IN NUMBER);
END pkg_producto;
/
CREATE OR REPLACE PACKAGE BODY pkg_producto AS
 PROCEDURE crear(p_codigo IN VARCHAR2,p_nombre IN VARCHAR2,p_categoria IN NUMBER,p_marca IN VARCHAR2,p_precio IN NUMBER,p_descripcion IN VARCHAR2,p_id OUT NUMBER) IS
 BEGIN
  IF TRIM(p_nombre) IS NULL OR TRIM(p_codigo) IS NULL OR p_precio < 0 THEN
   RAISE_APPLICATION_ERROR(-20101,'Nombre, codigo y precio son obligatorios'); END IF;
  SELECT seq_producto.NEXTVAL INTO p_id FROM dual;
  INSERT INTO producto(id_producto,codigo_producto,nombre,id_categoria,marca,precio_base,descripcion,estado)
  VALUES(p_id,UPPER(TRIM(p_codigo)),TRIM(p_nombre),p_categoria,p_marca,p_precio,p_descripcion,'ACTIVO');
 EXCEPTION WHEN DUP_VAL_ON_INDEX THEN RAISE_APPLICATION_ERROR(-20102,'Codigo de producto duplicado');
 END;
 PROCEDURE actualizar(p_id IN NUMBER,p_nombre IN VARCHAR2,p_categoria IN NUMBER,p_marca IN VARCHAR2,p_precio IN NUMBER,p_descripcion IN VARCHAR2) IS
 BEGIN
  IF TRIM(p_nombre) IS NULL OR p_precio < 0 THEN RAISE_APPLICATION_ERROR(-20103,'Datos invalidos'); END IF;
  UPDATE producto SET nombre=TRIM(p_nombre),id_categoria=p_categoria,marca=p_marca,precio_base=p_precio,descripcion=p_descripcion WHERE id_producto=p_id;
  IF SQL%ROWCOUNT=0 THEN RAISE_APPLICATION_ERROR(-20104,'Producto inexistente'); END IF;
 END;
 PROCEDURE consultar(p_id IN NUMBER,p_resultado OUT SYS_REFCURSOR) IS
 BEGIN OPEN p_resultado FOR SELECT * FROM producto WHERE id_producto=p_id; END;
 PROCEDURE listar(p_resultado OUT SYS_REFCURSOR) IS
 BEGIN OPEN p_resultado FOR SELECT p.id_producto,p.nombre,p.codigo_producto,p.precio_base,p.estado,c.nombre_categoria FROM producto p JOIN categoria c ON c.id_categoria=p.id_categoria ORDER BY p.nombre; END;
 PROCEDURE desactivar(p_id IN NUMBER) IS
 BEGIN UPDATE producto SET estado='INACTIVO' WHERE id_producto=p_id;
 IF SQL%ROWCOUNT=0 THEN RAISE_APPLICATION_ERROR(-20105,'Producto inexistente'); END IF; END;
 PROCEDURE eliminar(p_id IN NUMBER) IS
 BEGIN DELETE FROM producto WHERE id_producto=p_id;
 IF SQL%ROWCOUNT=0 THEN RAISE_APPLICATION_ERROR(-20106,'Producto inexistente'); END IF;
 EXCEPTION WHEN OTHERS THEN
 IF SQLCODE=-2292 THEN RAISE_APPLICATION_ERROR(-20107,'No puede eliminar producto con variantes o historial'); ELSE RAISE; END IF;
 END;
END pkg_producto;
/

CREATE OR REPLACE PACKAGE pkg_proveedor AS
 PROCEDURE crear(p_nit IN VARCHAR2,p_nombre IN VARCHAR2,p_correo IN VARCHAR2,p_telefono IN VARCHAR2,p_direccion IN VARCHAR2,p_id OUT NUMBER);
 PROCEDURE actualizar(p_id IN NUMBER,p_nombre IN VARCHAR2,p_correo IN VARCHAR2,p_telefono IN VARCHAR2,p_direccion IN VARCHAR2);
 PROCEDURE consultar(p_id IN NUMBER,p_resultado OUT SYS_REFCURSOR);
 PROCEDURE listar(p_resultado OUT SYS_REFCURSOR);
 PROCEDURE desactivar(p_id IN NUMBER);
 PROCEDURE eliminar(p_id IN NUMBER);
END pkg_proveedor;
/
CREATE OR REPLACE PACKAGE BODY pkg_proveedor AS
 PROCEDURE crear(p_nit IN VARCHAR2,p_nombre IN VARCHAR2,p_correo IN VARCHAR2,p_telefono IN VARCHAR2,p_direccion IN VARCHAR2,p_id OUT NUMBER) IS
 BEGIN
  IF TRIM(p_nit) IS NULL OR TRIM(p_nombre) IS NULL THEN RAISE_APPLICATION_ERROR(-20111,'NIT y nombre obligatorios'); END IF;
  SELECT seq_proveedor.NEXTVAL INTO p_id FROM dual;
  INSERT INTO proveedor(id_proveedor,nit,nombre,correo,telefono,direccion) VALUES(p_id,TRIM(p_nit),TRIM(p_nombre),LOWER(TRIM(p_correo)),p_telefono,p_direccion);
 EXCEPTION WHEN DUP_VAL_ON_INDEX THEN RAISE_APPLICATION_ERROR(-20112,'NIT duplicado'); END;
 PROCEDURE actualizar(p_id IN NUMBER,p_nombre IN VARCHAR2,p_correo IN VARCHAR2,p_telefono IN VARCHAR2,p_direccion IN VARCHAR2) IS
 BEGIN
  UPDATE proveedor SET nombre=p_nombre,correo=LOWER(TRIM(p_correo)),telefono=p_telefono,direccion=p_direccion WHERE id_proveedor=p_id;
  IF SQL%ROWCOUNT=0 THEN RAISE_APPLICATION_ERROR(-20113,'Proveedor inexistente'); END IF;
 END;
 PROCEDURE consultar(p_id IN NUMBER,p_resultado OUT SYS_REFCURSOR) IS
 BEGIN OPEN p_resultado FOR SELECT * FROM proveedor WHERE id_proveedor=p_id; END;
 PROCEDURE listar(p_resultado OUT SYS_REFCURSOR) IS
 BEGIN OPEN p_resultado FOR SELECT * FROM proveedor ORDER BY nombre; END;
 PROCEDURE desactivar(p_id IN NUMBER) IS
 BEGIN UPDATE proveedor SET estado='INACTIVO' WHERE id_proveedor=p_id;
 IF SQL%ROWCOUNT=0 THEN RAISE_APPLICATION_ERROR(-20114,'Proveedor inexistente'); END IF; END;
 PROCEDURE eliminar(p_id IN NUMBER) IS
 BEGIN DELETE FROM proveedor WHERE id_proveedor=p_id;
 IF SQL%ROWCOUNT=0 THEN RAISE_APPLICATION_ERROR(-20115,'Proveedor inexistente'); END IF;
 EXCEPTION WHEN OTHERS THEN
 IF SQLCODE=-2292 THEN RAISE_APPLICATION_ERROR(-20116,'Proveedor usado en suministros/compras: desactivelo'); ELSE RAISE; END IF;
 END;
END pkg_proveedor;
/

CREATE OR REPLACE PACKAGE pkg_variante AS
 PROCEDURE crear(p_producto IN NUMBER,p_sku IN VARCHAR2,p_talla IN VARCHAR2,p_color IN VARCHAR2,p_precio IN NUMBER,p_minimo IN NUMBER,p_id OUT NUMBER);
 PROCEDURE actualizar(p_id IN NUMBER,p_talla IN VARCHAR2,p_color IN VARCHAR2,p_precio IN NUMBER,p_minimo IN NUMBER);
 PROCEDURE consultar(p_id IN NUMBER,p_resultado OUT SYS_REFCURSOR);
 PROCEDURE listar(p_resultado OUT SYS_REFCURSOR);
 PROCEDURE desactivar(p_id IN NUMBER);
 PROCEDURE eliminar(p_id IN NUMBER);
END pkg_variante;
/
CREATE OR REPLACE PACKAGE BODY pkg_variante AS
 PROCEDURE crear(p_producto IN NUMBER,p_sku IN VARCHAR2,p_talla IN VARCHAR2,p_color IN VARCHAR2,p_precio IN NUMBER,p_minimo IN NUMBER,p_id OUT NUMBER) IS
 BEGIN
  IF p_precio < 0 OR p_minimo < 0 OR p_talla IS NULL OR p_color IS NULL THEN RAISE_APPLICATION_ERROR(-20121,'Valores de variante invalidos'); END IF;
  SELECT seq_variante.NEXTVAL INTO p_id FROM dual;
  INSERT INTO variante_producto(id_variante,id_producto,sku,talla,color,precio,stock_actual,stock_minimo)
  VALUES(p_id,p_producto,p_sku,p_talla,p_color,p_precio,0,p_minimo);
 EXCEPTION WHEN DUP_VAL_ON_INDEX THEN RAISE_APPLICATION_ERROR(-20122,'SKU duplicado'); END;
 PROCEDURE actualizar(p_id IN NUMBER,p_talla IN VARCHAR2,p_color IN VARCHAR2,p_precio IN NUMBER,p_minimo IN NUMBER) IS
 BEGIN
  IF p_precio<0 OR p_minimo<0 THEN RAISE_APPLICATION_ERROR(-20123,'Precio/minimo negativo'); END IF;
  UPDATE variante_producto SET talla=p_talla,color=p_color,precio=p_precio,stock_minimo=p_minimo WHERE id_variante=p_id;
  IF SQL%ROWCOUNT=0 THEN RAISE_APPLICATION_ERROR(-20124,'Variante inexistente'); END IF;
 END;
 PROCEDURE consultar(p_id IN NUMBER,p_resultado OUT SYS_REFCURSOR) IS
 BEGIN OPEN p_resultado FOR SELECT * FROM variante_producto WHERE id_variante=p_id; END;
 PROCEDURE listar(p_resultado OUT SYS_REFCURSOR) IS
 BEGIN OPEN p_resultado FOR SELECT v.id_variante,v.id_producto,p.nombre,v.sku,v.talla,v.color,v.precio,v.stock_actual,v.stock_minimo,v.estado FROM variante_producto v JOIN producto p ON p.id_producto=v.id_producto ORDER BY p.nombre,v.sku; END;
 PROCEDURE desactivar(p_id IN NUMBER) IS
 BEGIN UPDATE variante_producto SET estado='INACTIVO' WHERE id_variante=p_id;
 IF SQL%ROWCOUNT=0 THEN RAISE_APPLICATION_ERROR(-20125,'Variante inexistente'); END IF; END;
 PROCEDURE eliminar(p_id IN NUMBER) IS
 BEGIN DELETE FROM variante_producto WHERE id_variante=p_id;
 IF SQL%ROWCOUNT=0 THEN RAISE_APPLICATION_ERROR(-20126,'Variante inexistente'); END IF;
 EXCEPTION WHEN OTHERS THEN
 IF SQLCODE=-2292 THEN RAISE_APPLICATION_ERROR(-20127,'Variante con historial: desactivela'); ELSE RAISE; END IF;
 END;
END pkg_variante;
/

CREATE OR REPLACE PACKAGE pkg_compra AS
 PROCEDURE crear(p_proveedor IN NUMBER,p_id OUT NUMBER);
 PROCEDURE agregar_detalle(p_compra IN NUMBER,p_variante IN NUMBER,p_cantidad IN NUMBER,p_precio IN NUMBER);
 PROCEDURE actualizar_detalle(p_compra IN NUMBER,p_linea IN NUMBER,p_cantidad IN NUMBER,p_precio IN NUMBER);
 PROCEDURE eliminar_detalle(p_compra IN NUMBER,p_linea IN NUMBER);
 PROCEDURE aprobar(p_compra IN NUMBER);
 PROCEDURE cancelar(p_compra IN NUMBER);
 PROCEDURE consultar(p_compra IN NUMBER,p_resultado OUT SYS_REFCURSOR);
 PROCEDURE listar(p_resultado OUT SYS_REFCURSOR);
 PROCEDURE eliminar(p_compra IN NUMBER);
END pkg_compra;
/
CREATE OR REPLACE PACKAGE BODY pkg_compra AS
 PROCEDURE recalcular(p_compra IN NUMBER) IS
 BEGIN
  UPDATE compra SET valor_total=(SELECT NVL(SUM(cantidad*precio_compra),0) FROM detalle_compra WHERE id_compra=p_compra)
  WHERE id_compra=p_compra;
 END;
 PROCEDURE crear(p_proveedor IN NUMBER,p_id OUT NUMBER) IS v_estado VARCHAR2(12);
 BEGIN
  SELECT estado INTO v_estado FROM proveedor WHERE id_proveedor=p_proveedor;
  IF v_estado<>'ACTIVO' THEN RAISE_APPLICATION_ERROR(-20131,'Proveedor inactivo'); END IF;
  SELECT seq_compra.NEXTVAL INTO p_id FROM dual;
  INSERT INTO compra(id_compra,id_proveedor,estado,valor_total) VALUES(p_id,p_proveedor,'BORRADOR',0);
 EXCEPTION WHEN NO_DATA_FOUND THEN RAISE_APPLICATION_ERROR(-20132,'Proveedor inexistente'); END;
 PROCEDURE agregar_detalle(p_compra IN NUMBER,p_variante IN NUMBER,p_cantidad IN NUMBER,p_precio IN NUMBER) IS
 v_estado VARCHAR2(12); v_proveedor NUMBER; v_linea NUMBER;
 BEGIN
  IF p_cantidad<=0 OR p_precio<0 THEN RAISE_APPLICATION_ERROR(-20133,'Cantidad/precio de compra invalido'); END IF;
  SELECT estado,id_proveedor INTO v_estado,v_proveedor FROM compra WHERE id_compra=p_compra FOR UPDATE;
  IF v_estado<>'BORRADOR' THEN RAISE_APPLICATION_ERROR(-20134,'Solo editable en BORRADOR'); END IF;
  SELECT NVL(MAX(num_linea),0)+1 INTO v_linea FROM detalle_compra WHERE id_compra=p_compra;
  INSERT INTO detalle_compra(id_compra,num_linea,id_proveedor,id_variante,cantidad,precio_compra)
  VALUES(p_compra,v_linea,v_proveedor,p_variante,p_cantidad,p_precio);
  recalcular(p_compra);
 EXCEPTION WHEN NO_DATA_FOUND THEN RAISE_APPLICATION_ERROR(-20135,'Compra no existe');
 WHEN DUP_VAL_ON_INDEX THEN RAISE_APPLICATION_ERROR(-20136,'Variante ya incluida en compra');
 WHEN OTHERS THEN
  IF SQLCODE=-2291 THEN RAISE_APPLICATION_ERROR(-20137,'Variante no suministrada por este proveedor'); ELSE RAISE; END IF;
 END;
 PROCEDURE actualizar_detalle(p_compra IN NUMBER,p_linea IN NUMBER,p_cantidad IN NUMBER,p_precio IN NUMBER) IS v_estado VARCHAR2(12);
 BEGIN
  IF p_cantidad<=0 OR p_precio<0 THEN RAISE_APPLICATION_ERROR(-20138,'Cantidad/precio invalido'); END IF;
  SELECT estado INTO v_estado FROM compra WHERE id_compra=p_compra FOR UPDATE;
  IF v_estado<>'BORRADOR' THEN RAISE_APPLICATION_ERROR(-20139,'Compra no editable'); END IF;
  UPDATE detalle_compra SET cantidad=p_cantidad,precio_compra=p_precio WHERE id_compra=p_compra AND num_linea=p_linea;
  IF SQL%ROWCOUNT=0 THEN RAISE_APPLICATION_ERROR(-20140,'Detalle de compra inexistente'); END IF;
  recalcular(p_compra);
 END;
 PROCEDURE eliminar_detalle(p_compra IN NUMBER,p_linea IN NUMBER) IS v_estado VARCHAR2(12);
 BEGIN
  SELECT estado INTO v_estado FROM compra WHERE id_compra=p_compra FOR UPDATE;
  IF v_estado<>'BORRADOR' THEN RAISE_APPLICATION_ERROR(-20141,'Compra no editable'); END IF;
  DELETE FROM detalle_compra WHERE id_compra=p_compra AND num_linea=p_linea;
  IF SQL%ROWCOUNT=0 THEN RAISE_APPLICATION_ERROR(-20142,'Detalle inexistente'); END IF;
  recalcular(p_compra);
 END;
 PROCEDURE aprobar(p_compra IN NUMBER) IS v_estado VARCHAR2(12); v_cuenta NUMBER;
 BEGIN
  SELECT estado INTO v_estado FROM compra WHERE id_compra=p_compra FOR UPDATE;
  IF v_estado<>'BORRADOR' THEN RAISE_APPLICATION_ERROR(-20143,'Compra ya procesada'); END IF;
  SELECT COUNT(*) INTO v_cuenta FROM detalle_compra WHERE id_compra=p_compra;
  IF v_cuenta=0 THEN RAISE_APPLICATION_ERROR(-20144,'Compra sin detalles'); END IF;
  UPDATE compra SET estado='APROBADA' WHERE id_compra=p_compra;
  FOR d IN (SELECT id_variante,SUM(cantidad) AS cantidad FROM detalle_compra WHERE id_compra=p_compra GROUP BY id_variante) LOOP
   INSERT INTO movimiento_inventario(id_movimiento,id_variante,id_compra,fecha_hora,tipo,cantidad,motivo)
   VALUES(seq_movimiento.NEXTVAL,d.id_variante,p_compra,SYSTIMESTAMP,'ENTRADA',d.cantidad,'Compra aprobada');
  END LOOP;
 END;
 PROCEDURE cancelar(p_compra IN NUMBER) IS
 BEGIN UPDATE compra SET estado='CANCELADA' WHERE id_compra=p_compra AND estado='BORRADOR';
  IF SQL%ROWCOUNT=0 THEN RAISE_APPLICATION_ERROR(-20145,'Solo cancelar compras en BORRADOR'); END IF; END;
 PROCEDURE consultar(p_compra IN NUMBER,p_resultado OUT SYS_REFCURSOR) IS
 BEGIN OPEN p_resultado FOR SELECT * FROM compra WHERE id_compra=p_compra; END;
 PROCEDURE listar(p_resultado OUT SYS_REFCURSOR) IS
 BEGIN OPEN p_resultado FOR SELECT c.id_compra,c.fecha_compra,c.estado,c.valor_total,p.nombre AS proveedor FROM compra c JOIN proveedor p ON p.id_proveedor=c.id_proveedor ORDER BY c.fecha_compra DESC; END;
 PROCEDURE eliminar(p_compra IN NUMBER) IS v_estado VARCHAR2(12);
 BEGIN
  SELECT estado INTO v_estado FROM compra WHERE id_compra=p_compra FOR UPDATE;
  IF v_estado<>'BORRADOR' THEN RAISE_APPLICATION_ERROR(-20146,'Solo eliminar borradores'); END IF;
  DELETE FROM detalle_compra WHERE id_compra=p_compra;
  DELETE FROM compra WHERE id_compra=p_compra;
 EXCEPTION WHEN NO_DATA_FOUND THEN RAISE_APPLICATION_ERROR(-20147,'Compra inexistente'); END;
END pkg_compra;
/

CREATE OR REPLACE PACKAGE pkg_venta AS
 PROCEDURE crear(p_cliente IN NUMBER,p_vendedor IN NUMBER,p_direccion IN VARCHAR2,p_id OUT NUMBER);
 PROCEDURE agregar_detalle(p_venta IN NUMBER,p_variante IN NUMBER,p_cantidad IN NUMBER);
 PROCEDURE actualizar_detalle(p_venta IN NUMBER,p_linea IN NUMBER,p_cantidad IN NUMBER);
 PROCEDURE eliminar_detalle(p_venta IN NUMBER,p_linea IN NUMBER);
 PROCEDURE confirmar(p_venta IN NUMBER);
 PROCEDURE registrar_pago(p_venta IN NUMBER,p_monto IN NUMBER,p_metodo IN VARCHAR2,p_estado IN VARCHAR2,p_id_pago OUT NUMBER);
 PROCEDURE cambiar_estado(p_venta IN NUMBER,p_estado IN VARCHAR2);
 PROCEDURE cancelar(p_venta IN NUMBER);
 PROCEDURE consultar(p_venta IN NUMBER,p_resultado OUT SYS_REFCURSOR);
 PROCEDURE listar(p_resultado OUT SYS_REFCURSOR);
 PROCEDURE eliminar(p_venta IN NUMBER);
END pkg_venta;
/
CREATE OR REPLACE PACKAGE BODY pkg_venta AS
 PROCEDURE recalcular(p_venta IN NUMBER) IS
 BEGIN
  UPDATE venta SET total_venta=(SELECT NVL(SUM(cantidad*precio_unitario),0) FROM detalle_venta WHERE id_venta=p_venta)
  WHERE id_venta=p_venta;
 END;
 PROCEDURE crear(p_cliente IN NUMBER,p_vendedor IN NUMBER,p_direccion IN VARCHAR2,p_id OUT NUMBER) IS
 BEGIN
  SELECT seq_venta.NEXTVAL INTO p_id FROM dual;
  INSERT INTO venta(id_venta,id_cliente,id_vendedor,direccion_envio,estado,total_venta)
  VALUES(p_id,p_cliente,p_vendedor,p_direccion,'EN_CARRITO',0);
 EXCEPTION WHEN OTHERS THEN
  IF SQLCODE=-2291 THEN RAISE_APPLICATION_ERROR(-20151,'Cliente o vendedor inexistente'); ELSE RAISE; END IF;
 END;
 PROCEDURE agregar_detalle(p_venta IN NUMBER,p_variante IN NUMBER,p_cantidad IN NUMBER) IS
  v_estado VARCHAR2(20); v_precio NUMBER; v_linea NUMBER; v_activo VARCHAR2(12);
 BEGIN
  IF p_cantidad<=0 THEN RAISE_APPLICATION_ERROR(-20152,'Cantidad debe ser positiva'); END IF;
  SELECT estado INTO v_estado FROM venta WHERE id_venta=p_venta FOR UPDATE;
  IF v_estado<>'EN_CARRITO' THEN RAISE_APPLICATION_ERROR(-20153,'Solo se edita en carrito'); END IF;
  SELECT precio,estado INTO v_precio,v_activo FROM variante_producto WHERE id_variante=p_variante;
  IF v_activo<>'ACTIVO' THEN RAISE_APPLICATION_ERROR(-20154,'Variante inactiva'); END IF;
  SELECT NVL(MAX(num_linea),0)+1 INTO v_linea FROM detalle_venta WHERE id_venta=p_venta;
  INSERT INTO detalle_venta(id_venta,num_linea,id_variante,cantidad,precio_unitario) VALUES(p_venta,v_linea,p_variante,p_cantidad,v_precio);
  recalcular(p_venta);
 EXCEPTION WHEN DUP_VAL_ON_INDEX THEN RAISE_APPLICATION_ERROR(-20155,'Variante ya existe en carrito: modifique cantidad'); END;
 PROCEDURE actualizar_detalle(p_venta IN NUMBER,p_linea IN NUMBER,p_cantidad IN NUMBER) IS v_estado VARCHAR2(20);
 BEGIN
  IF p_cantidad<=0 THEN RAISE_APPLICATION_ERROR(-20156,'Cantidad debe ser positiva'); END IF;
  SELECT estado INTO v_estado FROM venta WHERE id_venta=p_venta FOR UPDATE;
  IF v_estado<>'EN_CARRITO' THEN RAISE_APPLICATION_ERROR(-20157,'Venta no editable'); END IF;
  UPDATE detalle_venta SET cantidad=p_cantidad WHERE id_venta=p_venta AND num_linea=p_linea;
  IF SQL%ROWCOUNT=0 THEN RAISE_APPLICATION_ERROR(-20158,'Linea de venta inexistente'); END IF;
  recalcular(p_venta);
 END;
 PROCEDURE eliminar_detalle(p_venta IN NUMBER,p_linea IN NUMBER) IS v_estado VARCHAR2(20);
 BEGIN
  SELECT estado INTO v_estado FROM venta WHERE id_venta=p_venta FOR UPDATE;
  IF v_estado<>'EN_CARRITO' THEN RAISE_APPLICATION_ERROR(-20159,'Venta no editable'); END IF;
  DELETE FROM detalle_venta WHERE id_venta=p_venta AND num_linea=p_linea;
  IF SQL%ROWCOUNT=0 THEN RAISE_APPLICATION_ERROR(-20160,'Linea no encontrada'); END IF;
  recalcular(p_venta);
 END;
 PROCEDURE confirmar(p_venta IN NUMBER) IS v_estado VARCHAR2(20); v_total NUMBER; v_lineas NUMBER;
 BEGIN
  SELECT estado,total_venta INTO v_estado,v_total FROM venta WHERE id_venta=p_venta FOR UPDATE;
  SELECT COUNT(*) INTO v_lineas FROM detalle_venta WHERE id_venta=p_venta;
  IF v_estado<>'EN_CARRITO' OR v_lineas=0 OR v_total<=0 THEN RAISE_APPLICATION_ERROR(-20161,'Carrito vacio o estado no valido'); END IF;
  UPDATE venta SET estado='PENDIENTE_PAGO' WHERE id_venta=p_venta;
 END;
 PROCEDURE registrar_pago(p_venta IN NUMBER,p_monto IN NUMBER,p_metodo IN VARCHAR2,p_estado IN VARCHAR2,p_id_pago OUT NUMBER) IS
  v_estado VARCHAR2(20); v_total NUMBER; v_aprobado NUMBER;
 BEGIN
  IF p_monto<=0 OR p_estado NOT IN ('APROBADO','RECHAZADO','PENDIENTE') THEN RAISE_APPLICATION_ERROR(-20162,'Pago invalido'); END IF;
  SELECT estado,total_venta INTO v_estado,v_total FROM venta WHERE id_venta=p_venta FOR UPDATE;
  IF v_estado<>'PENDIENTE_PAGO' THEN RAISE_APPLICATION_ERROR(-20163,'Venta no pendiente de pago'); END IF;
  SELECT seq_pago.NEXTVAL INTO p_id_pago FROM dual;
  INSERT INTO pago(id_pago,id_venta,monto,metodo,estado) VALUES(p_id_pago,p_venta,p_monto,UPPER(TRIM(p_metodo)),p_estado);
  SELECT NVL(SUM(monto),0) INTO v_aprobado FROM pago WHERE id_venta=p_venta AND estado='APROBADO';
  IF v_aprobado >= v_total THEN
   -- Mismo orden y bloqueos de variantes; trigger valida stock de forma atomica.
   -- Se hace primero el cambio de estado: si alguna salida falla, rollback revierte pago+estado+movimientos.
   UPDATE venta SET estado='PAGADO' WHERE id_venta=p_venta;
   FOR d IN (SELECT id_variante,SUM(cantidad) cantidad FROM detalle_venta WHERE id_venta=p_venta GROUP BY id_variante ORDER BY id_variante) LOOP
    INSERT INTO movimiento_inventario(id_movimiento,id_variante,id_venta,fecha_hora,tipo,cantidad,motivo)
    VALUES(seq_movimiento.NEXTVAL,d.id_variante,p_venta,SYSTIMESTAMP,'SALIDA',d.cantidad,'Venta pagada');
   END LOOP;
  END IF;
 END;
 PROCEDURE cambiar_estado(p_venta IN NUMBER,p_estado IN VARCHAR2) IS
 BEGIN
  IF p_estado NOT IN ('ENVIADO','ENTREGADO') THEN RAISE_APPLICATION_ERROR(-20164,'Solo se permite avanzar envio/entrega'); END IF;
  UPDATE venta SET estado=p_estado WHERE id_venta=p_venta;
  IF SQL%ROWCOUNT=0 THEN RAISE_APPLICATION_ERROR(-20165,'Venta inexistente'); END IF;
 END;
 PROCEDURE cancelar(p_venta IN NUMBER) IS
 BEGIN UPDATE venta SET estado='CANCELADO' WHERE id_venta=p_venta AND estado IN ('EN_CARRITO','PENDIENTE_PAGO');
  IF SQL%ROWCOUNT=0 THEN RAISE_APPLICATION_ERROR(-20166,'Solo cancelar carrito o pendiente de pago'); END IF; END;
 PROCEDURE consultar(p_venta IN NUMBER,p_resultado OUT SYS_REFCURSOR) IS
 BEGIN OPEN p_resultado FOR SELECT * FROM vw_resumen_ventas WHERE id_venta=p_venta; END;
 PROCEDURE listar(p_resultado OUT SYS_REFCURSOR) IS
 BEGIN OPEN p_resultado FOR SELECT * FROM vw_resumen_ventas ORDER BY fecha_venta DESC; END;
 PROCEDURE eliminar(p_venta IN NUMBER) IS v_estado VARCHAR2(20); v_cuenta NUMBER;
 BEGIN
  SELECT estado INTO v_estado FROM venta WHERE id_venta=p_venta FOR UPDATE;
  SELECT COUNT(*) INTO v_cuenta FROM pago WHERE id_venta=p_venta;
  IF v_estado<>'EN_CARRITO' OR v_cuenta>0 THEN RAISE_APPLICATION_ERROR(-20167,'Solo eliminar carritos sin pagos'); END IF;
  DELETE FROM detalle_venta WHERE id_venta=p_venta;
  DELETE FROM venta WHERE id_venta=p_venta;
 EXCEPTION WHEN NO_DATA_FOUND THEN RAISE_APPLICATION_ERROR(-20168,'Venta inexistente'); END;
END pkg_venta;
/


PROMPT === 02_PL_SQL/05_paquetes_complementarios.sql ===

-- PAQUETES COMPLEMENTARIOS PARA ADMINISTRAR DOMINIO DINAMICO Y RELACION M:N.
CREATE OR REPLACE PACKAGE pkg_categoria AS
 PROCEDURE crear(p_nombre IN VARCHAR2,p_descripcion IN VARCHAR2,p_id OUT NUMBER);
 PROCEDURE actualizar(p_id IN NUMBER,p_nombre IN VARCHAR2,p_descripcion IN VARCHAR2);
 PROCEDURE consultar(p_id IN NUMBER,p_resultado OUT SYS_REFCURSOR);
 PROCEDURE listar(p_resultado OUT SYS_REFCURSOR);
 PROCEDURE eliminar(p_id IN NUMBER);
END pkg_categoria;
/
CREATE OR REPLACE PACKAGE BODY pkg_categoria AS
 PROCEDURE crear(p_nombre IN VARCHAR2,p_descripcion IN VARCHAR2,p_id OUT NUMBER) IS
 BEGIN
  IF TRIM(p_nombre) IS NULL THEN RAISE_APPLICATION_ERROR(-20201,'Categoria requiere nombre'); END IF;
  SELECT seq_categoria.NEXTVAL INTO p_id FROM dual;
  INSERT INTO categoria(id_categoria,nombre_categoria,descripcion) VALUES(p_id,TRIM(p_nombre),p_descripcion);
 EXCEPTION WHEN DUP_VAL_ON_INDEX THEN RAISE_APPLICATION_ERROR(-20202,'Categoria duplicada'); END;
 PROCEDURE actualizar(p_id IN NUMBER,p_nombre IN VARCHAR2,p_descripcion IN VARCHAR2) IS
 BEGIN
  UPDATE categoria SET nombre_categoria=p_nombre,descripcion=p_descripcion WHERE id_categoria=p_id;
  IF SQL%ROWCOUNT=0 THEN RAISE_APPLICATION_ERROR(-20203,'Categoria inexistente'); END IF;
 END;
 PROCEDURE consultar(p_id IN NUMBER,p_resultado OUT SYS_REFCURSOR) IS
 BEGIN OPEN p_resultado FOR SELECT * FROM categoria WHERE id_categoria=p_id; END;
 PROCEDURE listar(p_resultado OUT SYS_REFCURSOR) IS
 BEGIN OPEN p_resultado FOR SELECT * FROM categoria ORDER BY nombre_categoria; END;
 PROCEDURE eliminar(p_id IN NUMBER) IS
 BEGIN DELETE FROM categoria WHERE id_categoria=p_id;
 IF SQL%ROWCOUNT=0 THEN RAISE_APPLICATION_ERROR(-20204,'Categoria inexistente'); END IF;
 EXCEPTION WHEN OTHERS THEN
 IF SQLCODE=-2292 THEN RAISE_APPLICATION_ERROR(-20205,'Categoria referenciada por productos'); ELSE RAISE; END IF;
 END;
END pkg_categoria;
/
CREATE OR REPLACE PACKAGE pkg_suministro AS
 PROCEDURE asociar(p_proveedor IN NUMBER,p_variante IN NUMBER,p_costo IN NUMBER);
 PROCEDURE actualizar_costo(p_proveedor IN NUMBER,p_variante IN NUMBER,p_costo IN NUMBER);
 PROCEDURE consultar(p_proveedor IN NUMBER,p_variante IN NUMBER,p_resultado OUT SYS_REFCURSOR);
 PROCEDURE listar(p_resultado OUT SYS_REFCURSOR);
 PROCEDURE eliminar(p_proveedor IN NUMBER,p_variante IN NUMBER);
END pkg_suministro;
/
CREATE OR REPLACE PACKAGE BODY pkg_suministro AS
 PROCEDURE asociar(p_proveedor IN NUMBER,p_variante IN NUMBER,p_costo IN NUMBER) IS
 BEGIN
  IF p_costo<0 THEN RAISE_APPLICATION_ERROR(-20211,'Costo no puede ser negativo'); END IF;
  INSERT INTO suministro(id_proveedor,id_variante,costo_referencial) VALUES(p_proveedor,p_variante,p_costo);
 EXCEPTION WHEN DUP_VAL_ON_INDEX THEN RAISE_APPLICATION_ERROR(-20212,'Proveedor y variante ya estan asociados'); END;
 PROCEDURE actualizar_costo(p_proveedor IN NUMBER,p_variante IN NUMBER,p_costo IN NUMBER) IS
 BEGIN
  IF p_costo<0 THEN RAISE_APPLICATION_ERROR(-20213,'Costo negativo'); END IF;
  UPDATE suministro SET costo_referencial=p_costo WHERE id_proveedor=p_proveedor AND id_variante=p_variante;
  IF SQL%ROWCOUNT=0 THEN RAISE_APPLICATION_ERROR(-20214,'Suministro inexistente'); END IF;
 END;
 PROCEDURE consultar(p_proveedor IN NUMBER,p_variante IN NUMBER,p_resultado OUT SYS_REFCURSOR) IS
 BEGIN OPEN p_resultado FOR SELECT * FROM suministro WHERE id_proveedor=p_proveedor AND id_variante=p_variante; END;
 PROCEDURE listar(p_resultado OUT SYS_REFCURSOR) IS
 BEGIN OPEN p_resultado FOR SELECT p.nombre proveedor,v.sku,s.costo_referencial FROM suministro s JOIN proveedor p ON p.id_proveedor=s.id_proveedor JOIN variante_producto v ON v.id_variante=s.id_variante ORDER BY p.nombre,v.sku; END;
 PROCEDURE eliminar(p_proveedor IN NUMBER,p_variante IN NUMBER) IS
 BEGIN
  DELETE FROM suministro WHERE id_proveedor=p_proveedor AND id_variante=p_variante;
  IF SQL%ROWCOUNT=0 THEN RAISE_APPLICATION_ERROR(-20215,'Suministro inexistente'); END IF;
 EXCEPTION WHEN OTHERS THEN
 IF SQLCODE=-2292 THEN RAISE_APPLICATION_ERROR(-20216,'Suministro utilizado por detalle de compra'); ELSE RAISE; END IF;
 END;
END pkg_suministro;
/


PROMPT === 02_PL_SQL/06_paquete_usuarios.sql ===

-- Gestion de cuentas: subtipo CLIENTE. Password recibido ya hasheado con BCrypt desde la app.
CREATE OR REPLACE PACKAGE pkg_usuario AS
 PROCEDURE registrar_cliente(p_nombres IN VARCHAR2,p_apellidos IN VARCHAR2,p_telefono IN VARCHAR2,p_direccion IN VARCHAR2,p_correo IN VARCHAR2,p_password_hash IN VARCHAR2,p_id OUT NUMBER);
 PROCEDURE actualizar_cliente(p_id IN NUMBER,p_nombres IN VARCHAR2,p_apellidos IN VARCHAR2,p_telefono IN VARCHAR2,p_direccion IN VARCHAR2);
 PROCEDURE consultar(p_id IN NUMBER,p_resultado OUT SYS_REFCURSOR);
 PROCEDURE listar(p_resultado OUT SYS_REFCURSOR);
 PROCEDURE desactivar(p_id IN NUMBER);
 PROCEDURE eliminar(p_id IN NUMBER);
END pkg_usuario;
/
CREATE OR REPLACE PACKAGE BODY pkg_usuario AS
 PROCEDURE registrar_cliente(p_nombres IN VARCHAR2,p_apellidos IN VARCHAR2,p_telefono IN VARCHAR2,p_direccion IN VARCHAR2,p_correo IN VARCHAR2,p_password_hash IN VARCHAR2,p_id OUT NUMBER) IS
 BEGIN
  IF TRIM(p_nombres) IS NULL OR TRIM(p_apellidos) IS NULL OR LENGTH(p_password_hash)<55 THEN
    RAISE_APPLICATION_ERROR(-20301,'Datos o hash de contrasena invalidos'); END IF;
  SELECT seq_usuario.NEXTVAL INTO p_id FROM dual;
  INSERT INTO usuario(id_usuario,nombres,apellidos,telefono,direccion,correo,password_hash)
  VALUES(p_id,TRIM(p_nombres),TRIM(p_apellidos),p_telefono,p_direccion,p_correo,p_password_hash);
  INSERT INTO cliente(id_usuario,fecha_cliente) VALUES(p_id,SYSDATE);
 EXCEPTION WHEN DUP_VAL_ON_INDEX THEN RAISE_APPLICATION_ERROR(-20302,'Correo ya registrado'); END;
 PROCEDURE actualizar_cliente(p_id IN NUMBER,p_nombres IN VARCHAR2,p_apellidos IN VARCHAR2,p_telefono IN VARCHAR2,p_direccion IN VARCHAR2) IS
 BEGIN
  UPDATE usuario SET nombres=p_nombres,apellidos=p_apellidos,telefono=p_telefono,direccion=p_direccion WHERE id_usuario=p_id;
  IF SQL%ROWCOUNT=0 THEN RAISE_APPLICATION_ERROR(-20303,'Usuario no encontrado'); END IF;
 END;
 PROCEDURE consultar(p_id IN NUMBER,p_resultado OUT SYS_REFCURSOR) IS
 BEGIN OPEN p_resultado FOR SELECT id_usuario,nombres,apellidos,telefono,direccion,correo,estado FROM usuario WHERE id_usuario=p_id; END;
 PROCEDURE listar(p_resultado OUT SYS_REFCURSOR) IS
 BEGIN OPEN p_resultado FOR SELECT id_usuario,nombres,apellidos,correo,estado FROM usuario ORDER BY id_usuario; END;
 PROCEDURE desactivar(p_id IN NUMBER) IS
 BEGIN UPDATE usuario SET estado='INACTIVO' WHERE id_usuario=p_id;
 IF SQL%ROWCOUNT=0 THEN RAISE_APPLICATION_ERROR(-20304,'Usuario no encontrado'); END IF; END;
 PROCEDURE eliminar(p_id IN NUMBER) IS
 BEGIN
  DELETE FROM cliente WHERE id_usuario=p_id;
  DELETE FROM usuario WHERE id_usuario=p_id;
  IF SQL%ROWCOUNT=0 THEN RAISE_APPLICATION_ERROR(-20305,'Usuario inexistente'); END IF;
 EXCEPTION WHEN OTHERS THEN
  IF SQLCODE=-2292 THEN RAISE_APPLICATION_ERROR(-20306,'Usuario con historial: desactivar en vez de eliminar'); ELSE RAISE; END IF;
 END;
END pkg_usuario;
/


PROMPT DDL completo. Verifique USER_ERRORS antes de ejecutar DATOS.sql.
SELECT name,type,line,text FROM user_errors WHERE name LIKE 'PKG_%' OR name LIKE 'TRG_%' ORDER BY name,type,sequence;


-- ====================================================================
-- 2. PAQUETES DE ACCESO MVC/JDBC: SOLO LLAMADAS DESDE JAVA
-- ====================================================================

-- HIDEFIT - API DE LECTURA PARA SPRING MVC / JDBC SIN ORM
-- El instalador ya ejecuto las definiciones de tablas antes de esta seccion.
-- SQL solo reside en Oracle; la app Java usa CallableStatement y SYS_REFCURSOR.
SET SERVEROUTPUT ON SIZE UNLIMITED;
CREATE OR REPLACE PACKAGE PKG_APP_CONSULTAS AS
  PROCEDURE catalogo(p_cursor OUT SYS_REFCURSOR);
  PROCEDURE productos(p_cursor OUT SYS_REFCURSOR);
  PROCEDURE categorias(p_cursor OUT SYS_REFCURSOR);
  PROCEDURE suministros(p_cursor OUT SYS_REFCURSOR);
  PROCEDURE ventas_vendedor(p_vendedor IN NUMBER, p_cursor OUT SYS_REFCURSOR);
  PROCEDURE proveedores(p_cursor OUT SYS_REFCURSOR);
  PROCEDURE compras(p_cursor OUT SYS_REFCURSOR);
  PROCEDURE inventario(p_cursor OUT SYS_REFCURSOR);
  PROCEDURE alertas(p_cursor OUT SYS_REFCURSOR);
  PROCEDURE ventas(p_cursor OUT SYS_REFCURSOR);
  PROCEDURE ventas_cliente(p_cliente IN NUMBER, p_cursor OUT SYS_REFCURSOR);
  PROCEDURE clientes(p_cursor OUT SYS_REFCURSOR);
  PROCEDURE tablas(p_cursor OUT SYS_REFCURSOR);
  PROCEDURE procedimientos(p_cursor OUT SYS_REFCURSOR);
  PROCEDURE usuarios(p_cursor OUT SYS_REFCURSOR);
  PROCEDURE resumen(p_cursor OUT SYS_REFCURSOR);
END PKG_APP_CONSULTAS;
/

CREATE OR REPLACE PACKAGE BODY PKG_APP_CONSULTAS AS

  PROCEDURE catalogo(p_cursor OUT SYS_REFCURSOR) IS
  BEGIN
    OPEN p_cursor FOR
      SELECT v.id_variante,v.sku,v.talla,v.color,v.precio,v.stock_actual,p.nombre,p.marca,c.nombre_categoria FROM variante_producto v JOIN producto p ON p.id_producto=v.id_producto JOIN categoria c ON c.id_categoria=p.id_categoria WHERE p.estado='ACTIVO' AND v.estado='ACTIVO' ORDER BY p.nombre,v.sku;
  END catalogo;

  PROCEDURE productos(p_cursor OUT SYS_REFCURSOR) IS
  BEGIN
    OPEN p_cursor FOR
      SELECT p.id_producto,p.codigo_producto,p.nombre,p.precio_base,p.estado,c.nombre_categoria FROM producto p JOIN categoria c ON p.id_categoria=c.id_categoria ORDER BY p.id_producto;
  END productos;

  PROCEDURE categorias(p_cursor OUT SYS_REFCURSOR) IS
  BEGIN
    OPEN p_cursor FOR
      SELECT id_categoria,nombre_categoria FROM categoria ORDER BY nombre_categoria;
  END categorias;

  PROCEDURE suministros(p_cursor OUT SYS_REFCURSOR) IS
  BEGIN
    OPEN p_cursor FOR
      SELECT s.id_proveedor,s.id_variante,p.nombre proveedor,v.sku,s.costo_referencial FROM suministro s JOIN proveedor p ON p.id_proveedor=s.id_proveedor JOIN variante_producto v ON v.id_variante=s.id_variante ORDER BY p.nombre,v.sku;
  END suministros;

  PROCEDURE ventas_vendedor(p_vendedor IN NUMBER, p_cursor OUT SYS_REFCURSOR) IS
  BEGIN
    OPEN p_cursor FOR
      SELECT w.* FROM vw_resumen_ventas w JOIN venta v ON v.id_venta=w.id_venta WHERE v.id_vendedor=p_vendedor ORDER BY w.id_venta DESC;
  END ventas_vendedor;

  PROCEDURE proveedores(p_cursor OUT SYS_REFCURSOR) IS
  BEGIN
    OPEN p_cursor FOR
      SELECT * FROM proveedor ORDER BY id_proveedor;
  END proveedores;

  PROCEDURE compras(p_cursor OUT SYS_REFCURSOR) IS
  BEGIN
    OPEN p_cursor FOR
      SELECT c.id_compra,p.nombre proveedor,c.estado,c.valor_total,c.fecha_compra FROM compra c JOIN proveedor p ON p.id_proveedor=c.id_proveedor ORDER BY c.id_compra DESC;
  END compras;

  PROCEDURE inventario(p_cursor OUT SYS_REFCURSOR) IS
  BEGIN
    OPEN p_cursor FOR
      SELECT v.id_variante,p.nombre,v.sku,v.stock_actual,v.stock_minimo FROM variante_producto v JOIN producto p ON p.id_producto=v.id_producto ORDER BY v.stock_actual,v.sku;
  END inventario;

  PROCEDURE alertas(p_cursor OUT SYS_REFCURSOR) IS
  BEGIN
    OPEN p_cursor FOR
      SELECT a.id_alerta,a.estado_alerta,a.fecha_alerta,v.sku,p.nombre FROM alerta_reabastecimiento a JOIN variante_producto v ON v.id_variante=a.id_variante JOIN producto p ON p.id_producto=v.id_producto WHERE a.estado_alerta='PENDIENTE' ORDER BY a.fecha_alerta DESC;
  END alertas;

  PROCEDURE ventas(p_cursor OUT SYS_REFCURSOR) IS
  BEGIN
    OPEN p_cursor FOR
      SELECT * FROM vw_resumen_ventas ORDER BY id_venta DESC;
  END ventas;

  PROCEDURE ventas_cliente(p_cliente IN NUMBER, p_cursor OUT SYS_REFCURSOR) IS
  BEGIN
    OPEN p_cursor FOR
      SELECT * FROM vw_resumen_ventas WHERE id_cliente=p_cliente ORDER BY id_venta DESC;
  END ventas_cliente;

  PROCEDURE clientes(p_cursor OUT SYS_REFCURSOR) IS
  BEGIN
    OPEN p_cursor FOR
      SELECT c.id_usuario,u.nombres,u.apellidos FROM cliente c JOIN usuario u ON u.id_usuario=c.id_usuario ORDER BY c.id_usuario;
  END clientes;

  PROCEDURE tablas(p_cursor OUT SYS_REFCURSOR) IS
  BEGIN
    OPEN p_cursor FOR
      SELECT table_name FROM user_tables ORDER BY table_name;
  END tablas;

  PROCEDURE procedimientos(p_cursor OUT SYS_REFCURSOR) IS
  BEGIN
    OPEN p_cursor FOR
      SELECT object_name,procedure_name FROM user_procedures WHERE object_name LIKE 'PKG_%' AND procedure_name IS NOT NULL ORDER BY object_name,procedure_name;
  END procedimientos;

  PROCEDURE usuarios(p_cursor OUT SYS_REFCURSOR) IS
  BEGIN
    OPEN p_cursor FOR
      SELECT id_usuario,nombres,apellidos,correo,estado FROM usuario ORDER BY id_usuario;
  END usuarios;

  PROCEDURE resumen(p_cursor OUT SYS_REFCURSOR) IS
  BEGIN
    OPEN p_cursor FOR
      SELECT estado,COUNT(*) total,NVL(SUM(total_venta),0) valor FROM venta GROUP BY estado ORDER BY total DESC;
  END resumen;

END PKG_APP_CONSULTAS;

/

-- SEGURIDAD: autenticacion y comprobacion de propiedad, sin SQL en Java.
CREATE OR REPLACE PACKAGE PKG_APP_SEGURIDAD AS
  PROCEDURE CREDENCIALES(p_correo IN VARCHAR2, p_cursor OUT SYS_REFCURSOR);
  PROCEDURE ID_USUARIO(p_correo IN VARCHAR2, p_id OUT NUMBER);
  PROCEDURE VERIFICAR_PROPIEDAD(p_venta IN NUMBER, p_cliente IN NUMBER);
  PROCEDURE VERIFICAR_VENDEDOR(p_venta IN NUMBER, p_vendedor IN NUMBER);
END PKG_APP_SEGURIDAD;
/
CREATE OR REPLACE PACKAGE BODY PKG_APP_SEGURIDAD AS
  PROCEDURE CREDENCIALES(p_correo IN VARCHAR2, p_cursor OUT SYS_REFCURSOR) IS
  BEGIN
    OPEN p_cursor FOR
      SELECT u.correo,u.password_hash,u.estado,
        CASE WHEN a.id_usuario IS NOT NULL THEN 'ADMINISTRADOR'
             WHEN ve.id_usuario IS NOT NULL THEN 'VENDEDOR'
             WHEN c.id_usuario IS NOT NULL THEN 'CLIENTE'
             ELSE 'SIN_ROL' END rol
      FROM usuario u
      LEFT JOIN administrador a ON a.id_usuario=u.id_usuario
      LEFT JOIN vendedor ve ON ve.id_usuario=u.id_usuario
      LEFT JOIN cliente c ON c.id_usuario=u.id_usuario
      WHERE u.correo=LOWER(TRIM(p_correo));
  END;
  PROCEDURE ID_USUARIO(p_correo IN VARCHAR2, p_id OUT NUMBER) IS
  BEGIN
    SELECT id_usuario INTO p_id FROM usuario WHERE correo=LOWER(TRIM(p_correo));
  EXCEPTION WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20401,'Usuario no existe');
  END;
  PROCEDURE VERIFICAR_PROPIEDAD(p_venta IN NUMBER, p_cliente IN NUMBER) IS
    v_total NUMBER;
  BEGIN
    SELECT COUNT(*) INTO v_total FROM venta
    WHERE id_venta=p_venta AND id_cliente=p_cliente;
    IF v_total=0 THEN RAISE_APPLICATION_ERROR(-20402,'La venta no pertenece al cliente'); END IF;
  END;
  PROCEDURE VERIFICAR_VENDEDOR(p_venta IN NUMBER, p_vendedor IN NUMBER) IS
    v_total NUMBER;
  BEGIN
    SELECT COUNT(*) INTO v_total FROM venta
    WHERE id_venta=p_venta AND id_vendedor=p_vendedor;
    IF v_total=0 THEN RAISE_APPLICATION_ERROR(-20403,'Venta no asignada al vendedor'); END IF;
  END;
END PKG_APP_SEGURIDAD;
/
PROMPT === ESTADO DE LOS PAQUETES MVC ===
SELECT object_name,object_type,status FROM user_objects
WHERE object_name IN ('PKG_APP_CONSULTAS','PKG_APP_SEGURIDAD')
ORDER BY object_name,object_type;
PROMPT === ERRORES DE COMPILACION ===
SELECT name,type,line,text FROM user_errors
WHERE name IN ('PKG_APP_CONSULTAS','PKG_APP_SEGURIDAD')
ORDER BY name,sequence;


-- ====================================================================
-- 2B. CHECKOUT: CARRITO, DIRECCION DE ENVIO Y SOLICITUD DE PAGO
-- ====================================================================
-- Integra el antiguo script de actualizacion en este instalador maestro.
-- Debe instalarse despues de PKG_VENTA y PKG_APP_SEGURIDAD.
-- No necesita una entidad CARRITO adicional: VENTA.estado = EN_CARRITO.
-- La compra comienza en el catalogo; la direccion se indica al confirmar.
-- El pago del cliente inicia como PENDIENTE. Solo se aprueba por la app admin.
-- Este paquete no realiza cargos reales ni usa una pasarela bancaria.
-- Toda consulta y cambio de datos se ejecuta dentro de Oracle PL/SQL.
PROMPT === PAQUETE CHECKOUT (CARRITO, ENVIO Y PAGO) ===

CREATE OR REPLACE PACKAGE PKG_APP_CHECKOUT AS
  PROCEDURE DETALLES(p_venta IN NUMBER, p_cliente IN NUMBER, p_cursor OUT SYS_REFCURSOR);
  PROCEDURE AGREGAR(p_venta IN NUMBER, p_cliente IN NUMBER, p_variante IN NUMBER, p_cantidad IN NUMBER);
  PROCEDURE CAMBIAR_CANTIDAD(p_venta IN NUMBER, p_cliente IN NUMBER, p_linea IN NUMBER, p_cantidad IN NUMBER);
  PROCEDURE QUITAR(p_venta IN NUMBER, p_cliente IN NUMBER, p_linea IN NUMBER);
  PROCEDURE CONFIRMAR_ENVIO(p_venta IN NUMBER, p_cliente IN NUMBER, p_direccion IN VARCHAR2);
  PROCEDURE SOLICITAR_PAGO(p_venta IN NUMBER, p_cliente IN NUMBER, p_metodo IN VARCHAR2, p_id_pago OUT NUMBER);
  PROCEDURE PAGOS_PEDIDO(p_venta IN NUMBER, p_cliente IN NUMBER, p_cursor OUT SYS_REFCURSOR);
  PROCEDURE PAGOS_PENDIENTES(p_cursor OUT SYS_REFCURSOR);
  PROCEDURE APROBAR_PAGO(p_pago IN NUMBER);
END PKG_APP_CHECKOUT;
/

CREATE OR REPLACE PACKAGE BODY PKG_APP_CHECKOUT AS
  PROCEDURE VERIFICAR(p_venta IN NUMBER, p_cliente IN NUMBER, p_estado IN VARCHAR2 DEFAULT NULL) IS
    v_cliente NUMBER; v_estado VARCHAR2(20);
  BEGIN
    SELECT id_cliente, estado INTO v_cliente, v_estado FROM venta WHERE id_venta=p_venta;
    IF v_cliente<>p_cliente THEN
      RAISE_APPLICATION_ERROR(-20401,'Este carrito o pedido no pertenece al cliente');
    END IF;
    IF p_estado IS NOT NULL AND v_estado<>p_estado THEN
      RAISE_APPLICATION_ERROR(-20402,'El pedido no se encuentra en el estado requerido');
    END IF;
  EXCEPTION WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20403,'Pedido no encontrado');
  END;

  PROCEDURE DETALLES(p_venta IN NUMBER, p_cliente IN NUMBER, p_cursor OUT SYS_REFCURSOR) IS
  BEGIN
    VERIFICAR(p_venta,p_cliente);
    OPEN p_cursor FOR
      SELECT d.num_linea,d.id_variante,p.nombre,v.sku,v.color,v.talla,
             d.cantidad,d.precio_unitario,d.subtotal,v.stock_actual
      FROM detalle_venta d
      JOIN variante_producto v ON v.id_variante=d.id_variante
      JOIN producto p ON p.id_producto=v.id_producto
      WHERE d.id_venta=p_venta ORDER BY d.num_linea;
  END;

  PROCEDURE AGREGAR(p_venta IN NUMBER, p_cliente IN NUMBER, p_variante IN NUMBER, p_cantidad IN NUMBER) IS
    v_stock NUMBER; v_estado VARCHAR2(12); v_linea NUMBER; v_actual NUMBER;
  BEGIN
    VERIFICAR(p_venta,p_cliente,'EN_CARRITO');
    IF p_cantidad IS NULL OR p_cantidad<=0 THEN RAISE_APPLICATION_ERROR(-20404,'Cantidad invalida'); END IF;
    SELECT stock_actual,estado INTO v_stock,v_estado
      FROM variante_producto WHERE id_variante=p_variante FOR UPDATE;
    IF v_estado<>'ACTIVO' THEN RAISE_APPLICATION_ERROR(-20405,'La variante esta inactiva'); END IF;
    BEGIN
      SELECT num_linea,cantidad INTO v_linea,v_actual
        FROM detalle_venta WHERE id_venta=p_venta AND id_variante=p_variante;
    EXCEPTION WHEN NO_DATA_FOUND THEN v_linea:=NULL; v_actual:=0; END;
    IF v_actual+p_cantidad>v_stock THEN
      RAISE_APPLICATION_ERROR(-20406,'No hay existencias suficientes para esa cantidad');
    END IF;
    IF v_linea IS NULL THEN
      pkg_venta.agregar_detalle(p_venta,p_variante,p_cantidad);
    ELSE
      pkg_venta.actualizar_detalle(p_venta,v_linea,v_actual+p_cantidad);
    END IF;
  EXCEPTION WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20407,'La variante no existe');
  END;

  PROCEDURE CAMBIAR_CANTIDAD(p_venta IN NUMBER, p_cliente IN NUMBER, p_linea IN NUMBER, p_cantidad IN NUMBER) IS
    v_variante NUMBER; v_stock NUMBER;
  BEGIN
    VERIFICAR(p_venta,p_cliente,'EN_CARRITO');
    IF p_cantidad IS NULL OR p_cantidad<=0 THEN RAISE_APPLICATION_ERROR(-20408,'Cantidad invalida'); END IF;
    SELECT d.id_variante INTO v_variante FROM detalle_venta d
      WHERE d.id_venta=p_venta AND d.num_linea=p_linea;
    SELECT stock_actual INTO v_stock FROM variante_producto WHERE id_variante=v_variante FOR UPDATE;
    IF p_cantidad>v_stock THEN RAISE_APPLICATION_ERROR(-20409,'Cantidad superior al stock disponible'); END IF;
    pkg_venta.actualizar_detalle(p_venta,p_linea,p_cantidad);
  EXCEPTION WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20410,'Producto no encontrado dentro del carrito');
  END;

  PROCEDURE QUITAR(p_venta IN NUMBER, p_cliente IN NUMBER, p_linea IN NUMBER) IS
  BEGIN
    VERIFICAR(p_venta,p_cliente,'EN_CARRITO');
    pkg_venta.eliminar_detalle(p_venta,p_linea);
  END;

  PROCEDURE CONFIRMAR_ENVIO(p_venta IN NUMBER, p_cliente IN NUMBER, p_direccion IN VARCHAR2) IS
    v_stock NUMBER;
  BEGIN
    VERIFICAR(p_venta,p_cliente,'EN_CARRITO');
    IF TRIM(p_direccion) IS NULL OR LENGTH(TRIM(p_direccion))<8 THEN
      RAISE_APPLICATION_ERROR(-20411,'Indica una direccion de envio de al menos 8 caracteres');
    END IF;
    FOR d IN (SELECT id_variante,cantidad FROM detalle_venta WHERE id_venta=p_venta ORDER BY id_variante) LOOP
      SELECT stock_actual INTO v_stock FROM variante_producto WHERE id_variante=d.id_variante FOR UPDATE;
      IF v_stock<d.cantidad THEN RAISE_APPLICATION_ERROR(-20412,'Stock insuficiente; revisa el carrito'); END IF;
    END LOOP;
    UPDATE venta SET direccion_envio=TRIM(p_direccion) WHERE id_venta=p_venta;
    pkg_venta.confirmar(p_venta);
  END;

  PROCEDURE SOLICITAR_PAGO(p_venta IN NUMBER, p_cliente IN NUMBER, p_metodo IN VARCHAR2, p_id_pago OUT NUMBER) IS
    v_total NUMBER; v_aprobado NUMBER; v_pendiente NUMBER; v_metodo VARCHAR2(25);
  BEGIN
    VERIFICAR(p_venta,p_cliente,'PENDIENTE_PAGO');
    v_metodo:=UPPER(TRIM(p_metodo));
    IF v_metodo NOT IN ('TRANSFERENCIA','EFECTIVO') THEN
      RAISE_APPLICATION_ERROR(-20413,'Selecciona un metodo de pago permitido');
    END IF;
    SELECT total_venta INTO v_total FROM venta WHERE id_venta=p_venta FOR UPDATE;
    SELECT NVL(SUM(CASE WHEN estado='APROBADO' THEN monto ELSE 0 END),0),
           COUNT(CASE WHEN estado='PENDIENTE' THEN 1 END)
      INTO v_aprobado,v_pendiente FROM pago WHERE id_venta=p_venta;
    IF v_pendiente>0 THEN RAISE_APPLICATION_ERROR(-20414,'Ya existe una solicitud de pago pendiente de revision'); END IF;
    IF v_total<=v_aprobado THEN RAISE_APPLICATION_ERROR(-20415,'El pedido no tiene saldo pendiente'); END IF;
    -- Solo es una SOLICITUD registrada; no implica cobro electronico ni pago confirmado.
    pkg_venta.registrar_pago(p_venta,v_total-v_aprobado,v_metodo,'PENDIENTE',p_id_pago);
  END;

  PROCEDURE PAGOS_PEDIDO(p_venta IN NUMBER, p_cliente IN NUMBER, p_cursor OUT SYS_REFCURSOR) IS
  BEGIN
    VERIFICAR(p_venta,p_cliente);
    OPEN p_cursor FOR SELECT id_pago,monto,metodo,estado,fecha_pago FROM pago
      WHERE id_venta=p_venta ORDER BY fecha_pago DESC,id_pago DESC;
  END;

  PROCEDURE PAGOS_PENDIENTES(p_cursor OUT SYS_REFCURSOR) IS
  BEGIN
    OPEN p_cursor FOR
      SELECT pa.id_pago,pa.id_venta,pa.monto,pa.metodo,pa.fecha_pago,
             u.nombres||' '||u.apellidos cliente
      FROM pago pa JOIN venta v ON v.id_venta=pa.id_venta
      JOIN usuario u ON u.id_usuario=v.id_cliente
      WHERE pa.estado='PENDIENTE' AND v.estado='PENDIENTE_PAGO'
      ORDER BY pa.fecha_pago,pa.id_pago;
  END;

  PROCEDURE APROBAR_PAGO(p_pago IN NUMBER) IS
    v_venta NUMBER; v_monto NUMBER; v_pago_estado VARCHAR2(12);
    v_estado VARCHAR2(20); v_total NUMBER; v_abonado NUMBER;
  BEGIN
    SELECT id_venta INTO v_venta FROM pago WHERE id_pago=p_pago;
    SELECT estado,total_venta INTO v_estado,v_total
      FROM venta WHERE id_venta=v_venta FOR UPDATE;
    SELECT monto,estado INTO v_monto,v_pago_estado
      FROM pago WHERE id_pago=p_pago AND id_venta=v_venta FOR UPDATE;
    IF v_estado<>'PENDIENTE_PAGO' OR v_pago_estado<>'PENDIENTE' THEN
      RAISE_APPLICATION_ERROR(-20416,'Esta solicitud no se puede aprobar');
    END IF;
    SELECT NVL(SUM(monto),0) INTO v_abonado FROM pago
      WHERE id_venta=v_venta AND estado='APROBADO';
    IF v_abonado+v_monto>v_total THEN
      RAISE_APPLICATION_ERROR(-20417,'El pago supera el valor del pedido');
    END IF;
    UPDATE pago SET estado='APROBADO' WHERE id_pago=p_pago;
    IF v_abonado+v_monto>=v_total THEN
      UPDATE venta SET estado='PAGADO' WHERE id_venta=v_venta;
      FOR d IN (SELECT id_variante,SUM(cantidad) cantidad FROM detalle_venta
                WHERE id_venta=v_venta GROUP BY id_variante ORDER BY id_variante) LOOP
        INSERT INTO movimiento_inventario
          (id_movimiento,id_variante,id_venta,fecha_hora,tipo,cantidad,motivo)
        VALUES(seq_movimiento.NEXTVAL,d.id_variante,v_venta,SYSTIMESTAMP,
               'SALIDA',d.cantidad,'Venta pagada: pago validado por administrador');
      END LOOP;
    END IF;
    -- Los triggers controlan existencias. Si faltan, Oracle revierte el pago y la venta
    -- al propagarse la excepcion al backend transaccional.
  EXCEPTION WHEN NO_DATA_FOUND THEN RAISE_APPLICATION_ERROR(-20418,'Solicitud de pago inexistente');
  END;
END PKG_APP_CHECKOUT;
/

PROMPT === VERIFICACION DE PKG_APP_CHECKOUT ===
SELECT object_name, object_type, status FROM user_objects
WHERE object_name='PKG_APP_CHECKOUT' ORDER BY object_type;
SELECT name, type, line, text FROM user_errors
WHERE name='PKG_APP_CHECKOUT' ORDER BY sequence;

PROMPT === FIN DDL.sql: 18 tablas, incluyendo ADMINISTRADOR_PRODUCTO (GESTIONA) ===
PROMPT === EJECUTAR DATOS.sql SOLO si no hay errores ===
