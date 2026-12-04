# HideFit · Spring Boot + Oracle

Rediseño de la aplicación original con interfaz deportiva en índigo, menta y blanco. Las vistas son HTML/Thymeleaf funcionales, no capturas usadas como interfaz. Las imágenes de categorías son ilustrativas y locales. El catálogo, precios, stock, pedidos, pagos, indicadores y reportes se obtienen de Oracle; no hay métricas inventadas.

## Requisitos
- Java 17 o 21, Maven 3.9+, Oracle XE (PDB XEPDB1) y SQL Developer.
- La cuenta de esquema HIDEFIT debe tener instalados los paquetes del proyecto.

## 1. Preparar Oracle
**Si ya tienes la base de datos instalada:** detén la aplicación y abre una sesión nueva de SQL Developer como HIDEFIT (XEPDB1), sin cambios pendientes. Ejecuta con F5, uno por uno:

1. `database/00_DIAGNOSTICO.sql` — diagnóstico de la conexión.
2. `database/03_REPORTES_WEB.sql` — instala o recompila los reportes.
3. `database/08_ACTUALIZACION_FINAL.sql` — instala las cuatro funciones y el carrito atómico.
4. `database/11_VALIDACION_FINAL.sql` — comprueba objetos válidos.

Los scripts 03 y 08 no eliminan ni recargan datos; Oracle confirma implícitamente al ejecutar DDL. Si hay errores de compilación, corrígelos antes de iniciar Java. **No ejecutes `01_DDL.sql` ni `02_DATOS.sql` sobre tu base existente.**

**Solo para instalar desde cero:** ejecuta `00_CREAR_USUARIO.sql` como SYSTEM en XEPDB1 y después, como HIDEFIT, `01_DDL.sql`, `02_DATOS.sql`, `03_REPORTES_WEB.sql`, `08_ACTUALIZACION_FINAL.sql` y `11_VALIDACION_FINAL.sql` en ese orden. `01_DDL.sql` destruye y reconstruye el esquema del laboratorio.

## 2. Ejecutar en Windows (PowerShell)
Abre la carpeta que contiene `pom.xml`. Configura la contraseña real del esquema Oracle, no la contraseña de acceso web:

```powershell
$env:HIDEFIT_DB_URL = 'jdbc:oracle:thin:@//localhost:1521/XEPDB1'
$env:HIDEFIT_DB_USER = 'HIDEFIT'
$env:HIDEFIT_DB_PASSWORD = 'TU_CONTRASEÑA_ORACLE'
mvn clean test
mvn spring-boot:run
```

Abre http://localhost:8080/login. Si ya tienes una configuración local, puedes conservarla y ajustar las variables de entorno. No subas contraseñas a GitHub.

Usuarios de demostración de los datos originales (si ejecutaste DATOS.sql): `ana@hidefit.test` (cliente), `luis@hidefit.test` (vendedor), `admin@hidefit.test` (administrador). Contraseña web de demostración: `Demo12345!`. No utilizar esas credenciales en producción.

## 3. Vistas y funcionalidades
- Cliente: catálogo con filtros locales y orden por precio, carrito, envío, solicitud de pago, pedidos y reportes por categoría/producto con filtro de período.
- Vendedor: registro de ventas, selección de cliente, detalle y confirmación; indicadores de sus ventas.
- Administrador: panel con métricas y barras de ventas reales, productos/categorías/variantes, proveedores, compras, inventario/alertas, usuarios, pagos y diccionario Oracle.
- Los métodos de pago admitidos por el paquete de checkout son transferencia y efectivo. No se añadió una pasarela real, descuentos, tarifas de envío ni valoraciones que no existan en la base.

## Estructura
```text
src/main/java/co/edu/unicauca/hidefit/
  configuracion/    Seguridad Spring Security y BCrypt
  controlador/      13 controladores MVC por módulo; rutas HTTP y vistas
  modelo/           Modelo de cuenta; filas de Oracle conservadas por compatibilidad
  repositorio/      Contrato y llamadas CallableStatement a paquetes y funciones Oracle
  servicio/         Servicios de aplicación por módulo y VisualService de presentación
  dto/              Datos tipados para carrito, pagos y reportes
  excepcion/        Manejador global de errores MVC
src/main/resources/
  templates/        Vistas Thymeleaf por rol, comunes y fragmentos
  static/css/       CSS modular (style.css importa los módulos en orden)
  static/js/        ui.js y módulos ES para cada interacción
  static/img/       Recursos gráficos locales
  application.properties
src/test/java/      Pruebas unitarias y MVC con repositorio simulado
 database/          Scripts de instalación, actualización y pruebas Oracle
```

## Correcciones de la entrega final

| Requisito | Ruta de demostración | Implementación Oracle |
|---|---|---|
| CRUD producto | Administrador → Productos | PKG_PRODUCTO |
| CRUD proveedor | Administrador → Proveedores | PKG_PROVEEDOR |
| CRUD categoría | Administrador → Productos → Categorías | PKG_CATEGORIA |
| CRUD variante | Administrador → Productos → Variantes registradas | PKG_VARIANTE |
| Total histórico del cliente | Cliente → Mis reportes | FN_TOTAL_COMPRAS_CLIENTE |
| Total aprobado por proveedor | Administrador → Proveedores | FN_TOTAL_COMPRAS_PROVEEDOR |
| Validación de existencias | Cliente → Mi carrito | FN_VALIDAR_STOCK_VENTA |
| Pagos aprobados | Cliente → Mis pedidos | FN_TOTAL_PAGADO_VENTA |
| Carrito atómico | Cliente → Catálogo → Agregar | PKG_APP_FINAL.AGREGAR_CARRITO |

Las categorías y variantes tienen formularios de edición y eliminación con rutas POST protegidas por Spring Security y CSRF. Las variantes inactivas también aparecen en administración; no se cambia directamente el stock ni el SKU, de acuerdo con la firma de PKG_VARIANTE.ACTUALIZAR. Oracle impide eliminar registros referenciados. Para una prueba de eliminación exitosa usa registros nuevos sin dependencias (elimina primero la variante, luego el producto y finalmente la categoría).

## Verificación antes de sustentar

1. Ejecuta `mvn clean test` y luego `mvn spring-boot:run`.
2. Como administrador, crea, consulta, edita y elimina una categoría y una variante temporales sin dependencias; prueba igualmente producto y proveedor.
3. Como cliente, agrega una variante al carrito, cambia cantidad, verifica la disponibilidad, confirma envío y solicita pago. Aprueba como administrador y compara las existencias y pagos en Oracle. El stock mostrado en carrito es informativo, no una reserva.
4. Abre Mis reportes (total histórico y período), Mis pedidos (total pagado) y Proveedores (compras aprobadas).
5. Ejecuta `database/09_PRUEBAS_FINAL.sql` (transacciones y funciones, revierte registros temporales), `database/10_PRUEBAS_REPORTES.sql` (lectura), `database/11_VALIDACION_FINAL.sql` y `database/pruebas/07_PRUEBA_CRUD_4_PAQUETES_MEJORADA.sql` (16 operaciones CRUD). Usa sesiones nuevas sin DML pendiente; las secuencias pueden avanzar aun con rollback.
6. Guarda salidas reales y comprueba los cuatro computadores. El informe académico y los diagramas deben actualizarse por separado.

## Alcance de la validación

Se comprobaron estáticamente 13 firmas de llamadas Oracle y las cinco nuevas rutas POST. El repositorio, controlador y servicio compilaron con `javac --release 17` utilizando stubs de las dependencias externas (no sustituye Maven). `node --check` pasó para `ui.js`. Se agregaron pruebas MVC de las rutas y se conservaron los scripts de pruebas PL/SQL de la entrega. El entorno de preparación no dispone de Maven ni de Oracle; la compilación con dependencias reales, la ejecución de las pruebas Maven, el renderizado Thymeleaf y las pruebas de integración deben verificarse localmente. No se modificó el repositorio remoto.

## Arquitectura MVC por capas

La interfaz Thymeleaf envía solicitudes a un controlador específico; este delega al servicio de aplicación, que usa el contrato `HideFitRepository`. `OracleHideFitRepository` realiza las llamadas JDBC a PL/SQL. Los paquetes, triggers y funciones Oracle son la fuente de las reglas de negocio de base de datos. `VisualService` contiene únicamente utilidades de presentación. Spring Security conserva las restricciones por rol y CSRF.

- Controladores: Acceso, Dashboard, Catálogo, Cliente, Reporte, Vendedor, Producto, Proveedor, Compra, Inventario, AdminVenta, Usuario y Diccionario.
- Servicios: Usuario, Dashboard, Catálogo, Cliente, Reporte, Venta, Abastecimiento e Inventario. Las operaciones sencillas delegan al repositorio; las combinadas (por ejemplo, comprobar al vendedor antes de modificar su venta) se coordinan en el servicio.
- Vistas agrupadas en `autenticacion`, `comun`, `cliente`, `vendedor`, `administrador` y `fragmentos`.
- CSS dividido por responsabilidad; no hay atributos `style` ni `th:style` en las vistas. Las barras usan el elemento HTML `progress`. JavaScript modular externo, sin `onsubmit` ni otros eventos incrustados.
- Los formularios de producto y proveedor con ID editable envían el ID como parámetro a rutas fijas. Se conservan las rutas anteriores por ID, las URLs de navegación y las llamadas Oracle.
- Se mantuvieron los scripts SQL originales sin modificación; no se introduce un ORM ni se trasladan las reglas de la base a Java.

### Verificación

Ejecutar `mvn clean test` (pruebas MVC con repositorio simulado) y `mvn spring-boot:run` con la configuración Oracle indicada arriba. Comprobar los cuatro CRUD, reportes, carrito, pagos y compras con una instancia Oracle real. Las pruebas MVC incluyen los formularios de ID seleccionado; no sustituyen pruebas de integración con Oracle.

### Resultado de la revisión de esta refactorización

- 50 rutas originales conservadas y 4 nuevas rutas POST para formularios de ID editable; no hay rutas duplicadas.
- Archivos de `database/`, `HideFitRepository`, `OracleHideFitRepository` y `SecurityConfig` idénticos al ZIP de origen.
- 19 vistas HTML sin atributos de estilo ni eventos JavaScript inline. `error.html` conserva la ubicación convencional de Spring Boot.
- Sintaxis de los siete archivos JavaScript verificada con Node.js.
- Controladores, servicios, DTO y contrato del repositorio compilaron con Java 17 y stubs mínimos de las API de Spring. Esta verificación no sustituye la compilación con dependencias reales.
- Las pruebas MVC existentes fueron adaptadas, se agregaron dos pruebas para los formularios con ID editable y cuatro pruebas unitarias de servicios. No se ejecutaron con Maven: no estaba instalado y no se disponía de conexión a Maven Central ni de una instancia Oracle.
- No se cambió el esquema de la base de datos, la configuración de conexión, la paleta visual ni los datos de prueba. No se modificó el repositorio GitHub.
