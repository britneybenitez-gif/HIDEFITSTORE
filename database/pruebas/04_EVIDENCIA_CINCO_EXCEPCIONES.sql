-- HIDEFIT - evidencia de 5 excepciones de negocio.
-- Ejecutar como HIDEFIT en una instalacion de DEMOSTRACION con datos base.
-- El script usa solamente operaciones que fallan durante su validacion.
-- Por seguridad se hace ROLLBACK al finalizar. No se usa DDL.
-- Esperado: cinco mensajes OK con el codigo ORA correspondiente.
SET SERVEROUTPUT ON SIZE UNLIMITED;
SET DEFINE OFF;

DECLARE
  v_id NUMBER;
  v_ok NUMBER := 0;
  PROCEDURE comprobar(p_num NUMBER, p_obtenido NUMBER, p_esperado NUMBER, p_caso VARCHAR2) IS
  BEGIN
    IF p_obtenido = p_esperado THEN
      DBMS_OUTPUT.PUT_LINE('OK '||p_num||' - '||p_caso||' (ORA'||p_obtenido||')');
      v_ok := v_ok + 1;
    ELSE
      DBMS_OUTPUT.PUT_LINE('FALLO '||p_num||' - se esperaba '||p_esperado||' y recibimos '||p_obtenido);
    END IF;
  END;
BEGIN
  -- E01: producto sin codigo ni nombre. Debe abortar antes de INSERT.
  BEGIN
    pkg_producto.crear(NULL,NULL,1,'FitWear',1000,'Prueba',v_id);
    DBMS_OUTPUT.PUT_LINE('FALLO 1 - no se rechazo producto invalido');
  EXCEPTION WHEN OTHERS THEN comprobar(1,SQLCODE,-20101,'Producto requiere datos obligatorios'); END;

  -- E02: proveedor sin NIT.
  BEGIN
    pkg_proveedor.crear(NULL,'Prueba','correo@ejemplo.test','3000000','Cauca',v_id);
    DBMS_OUTPUT.PUT_LINE('FALLO 2 - no se rechazo proveedor sin NIT');
  EXCEPTION WHEN OTHERS THEN comprobar(2,SQLCODE,-20111,'Proveedor requiere NIT'); END;

  -- E03: variante con precio negativo.
  BEGIN
    pkg_variante.crear(1,'PRUEBA-INVALIDA','M','Negro',-5,2,v_id);
    DBMS_OUTPUT.PUT_LINE('FALLO 3 - no se rechazo precio negativo');
  EXCEPTION WHEN OTHERS THEN comprobar(3,SQLCODE,-20121,'Precio de variante negativo'); END;

  -- E04: categoria sin nombre.
  BEGIN
    pkg_categoria.crear(NULL,'Categoria invalida',v_id);
    DBMS_OUTPUT.PUT_LINE('FALLO 4 - no se rechazo categoria sin nombre');
  EXCEPTION WHEN OTHERS THEN comprobar(4,SQLCODE,-20201,'Categoria requiere nombre'); END;

  -- E05: alta de usuario con contrasena hash demasiado corta.
  BEGIN
    pkg_usuario.registrar_cliente('Prueba','Hash','3000000','Cauca',
      'prueba_hash@hidefit.test','invalido',v_id);
    DBMS_OUTPUT.PUT_LINE('FALLO 5 - no se rechazo hash invalido');
  EXCEPTION WHEN OTHERS THEN comprobar(5,SQLCODE,-20301,'Hash de contrasena invalido'); END;

  DBMS_OUTPUT.PUT_LINE('RESULTADO: '||v_ok||'/5 excepciones verificadas');
  ROLLBACK;
END;
/
