package co.edu.unicauca.hidefit.repositorio;

import java.math.BigDecimal;
import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.Types;
import java.util.List;
import java.util.Map;
import org.springframework.jdbc.core.ConnectionCallback;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.transaction.annotation.Transactional;

@Repository
public class OracleHideFitRepository implements HideFitRepository {
 private final JdbcTemplate jdbc;
 private final PasswordEncoder encoder;
 public OracleHideFitRepository(JdbcTemplate jdbc,PasswordEncoder encoder){this.jdbc=jdbc;this.encoder=encoder;}

 // Los CRUD administrativos incluyen variantes inactivas y categorias con descripcion.
 public List<Map<String,Object>> variantesAdministracion(){return cursor("{call PKG_VARIANTE.LISTAR(?)}",1,s->{});}
 public List<Map<String,Object>> carritoActivo(long cliente){return cursor("{call PKG_APP_FINAL.CARRITO_ACTIVO(?,?)}",2,s->s.setLong(1,cliente));}
 @Transactional public void agregarCarritoAtomico(long cliente,long variante,int cantidad){
  ejecutar("{call PKG_APP_FINAL.AGREGAR_CARRITO(?,?,?)}",s->{s.setLong(1,cliente);s.setLong(2,variante);s.setInt(3,cantidad);});
 }
 // Una funcion PL/SQL retorna su valor en el primer parametro JDBC.
 private BigDecimal consultarFuncion(String llamada,long id){
  return jdbc.execute((ConnectionCallback<BigDecimal>)c -> {
   try(CallableStatement st=c.prepareCall(llamada)){
    st.registerOutParameter(1,Types.NUMERIC);st.setLong(2,id);st.execute();return st.getBigDecimal(1);
   }
  });
 }
 public BigDecimal totalComprasCliente(long cliente){return consultarFuncion("{? = call FN_TOTAL_COMPRAS_CLIENTE(?)}",cliente);}
 public BigDecimal totalComprasProveedor(long proveedor){return consultarFuncion("{? = call FN_TOTAL_COMPRAS_PROVEEDOR(?)}",proveedor);}
 public boolean validarStockVenta(long venta){return BigDecimal.ONE.compareTo(consultarFuncion("{? = call FN_VALIDAR_STOCK_VENTA(?)}",venta))==0;}
 public BigDecimal totalPagadoVenta(long venta){return consultarFuncion("{? = call FN_TOTAL_PAGADO_VENTA(?)}",venta);}
 @Transactional public void actualizarCategoria(long id,String nombre,String descripcion){
  ejecutar("{call PKG_CATEGORIA.ACTUALIZAR(?,?,?)}",s->{s.setLong(1,id);s.setString(2,nombre);s.setString(3,descripcion);});
 }
 @Transactional public void eliminarCategoria(long id){ejecutar("{call PKG_CATEGORIA.ELIMINAR(?)}",s->s.setLong(1,id));}
 @Transactional public void actualizarVariante(long id,String talla,String color,BigDecimal precio,int minimo){
  ejecutar("{call PKG_VARIANTE.ACTUALIZAR(?,?,?,?,?)}",s->{s.setLong(1,id);s.setString(2,talla);s.setString(3,color);s.setBigDecimal(4,precio);s.setInt(5,minimo);});
 }
 @Transactional public void eliminarVariante(long id){ejecutar("{call PKG_VARIANTE.ELIMINAR(?)}",s->s.setLong(1,id));}
 @Transactional public void desactivarVariante(long id){ejecutar("{call PKG_VARIANTE.DESACTIVAR(?)}",s->s.setLong(1,id));}
 public List<Map<String,Object>> catalogo(){return cursor("{call PKG_APP_CONSULTAS.CATALOGO(?)}",1,s->{});}
 public List<Map<String,Object>> detallesCarrito(long venta,long cliente){
  return cursor("{call PKG_APP_CHECKOUT.DETALLES(?,?,?)}",3,s->{s.setLong(1,venta);s.setLong(2,cliente);});}
 public List<Map<String,Object>> pagosPedido(long venta,long cliente){
  return cursor("{call PKG_APP_CHECKOUT.PAGOS_PEDIDO(?,?,?)}",3,s->{s.setLong(1,venta);s.setLong(2,cliente);});}
 public List<Map<String,Object>> pagosPendientes(){return cursor("{call PKG_APP_CHECKOUT.PAGOS_PENDIENTES(?)}",1,s->{});}
 @Transactional public void agregarAlCarrito(long venta,long cliente,long variante,int cantidad){
  ejecutar("{call PKG_APP_CHECKOUT.AGREGAR(?,?,?,?)}",s->{s.setLong(1,venta);s.setLong(2,cliente);s.setLong(3,variante);s.setInt(4,cantidad);});}
 @Transactional public void cambiarCantidad(long venta,long cliente,long linea,int cantidad){
  ejecutar("{call PKG_APP_CHECKOUT.CAMBIAR_CANTIDAD(?,?,?,?)}",s->{s.setLong(1,venta);s.setLong(2,cliente);s.setLong(3,linea);s.setInt(4,cantidad);});}
 @Transactional public void quitarDelCarrito(long venta,long cliente,long linea){
  ejecutar("{call PKG_APP_CHECKOUT.QUITAR(?,?,?)}",s->{s.setLong(1,venta);s.setLong(2,cliente);s.setLong(3,linea);});}
 @Transactional public void confirmarEnvio(long venta,long cliente,String direccion){
  ejecutar("{call PKG_APP_CHECKOUT.CONFIRMAR_ENVIO(?,?,?)}",s->{s.setLong(1,venta);s.setLong(2,cliente);s.setString(3,direccion);});}
 @Transactional public long solicitarPago(long venta,long cliente,String metodo){
  return ejecutarId("{call PKG_APP_CHECKOUT.SOLICITAR_PAGO(?,?,?,?)}",4,s->{s.setLong(1,venta);s.setLong(2,cliente);s.setString(3,metodo);});}
 @Transactional public void aprobarSolicitudPago(long pago){
  ejecutar("{call PKG_APP_CHECKOUT.APROBAR_PAGO(?)}",s->s.setLong(1,pago));}
 public List<Map<String,Object>> productos(){return cursor("{call PKG_APP_REPORTES.PRODUCTOS_EDICION(?)}",1,s->{});}
 public List<Map<String,Object>> categorias(){return cursor("{call PKG_CATEGORIA.LISTAR(?)}",1,s->{});}
 public List<Map<String,Object>> suministros(){return cursor("{call PKG_APP_CONSULTAS.SUMINISTROS(?)}",1,s->{});}
 public List<Map<String,Object>> ventasVendedor(long id){return cursor("{call PKG_APP_CONSULTAS.VENTAS_VENDEDOR(?,?)}",2,s->s.setLong(1,id));}
 public void verificarVendedor(long venta,long vendedor){ejecutar("{call PKG_APP_SEGURIDAD.VERIFICAR_VENDEDOR(?,?)}",s->{s.setLong(1,venta);s.setLong(2,vendedor);});}
 public List<Map<String,Object>> proveedores(){return cursor("{call PKG_APP_CONSULTAS.PROVEEDORES(?)}",1,s->{});}
 public List<Map<String,Object>> compras(){return cursor("{call PKG_APP_CONSULTAS.COMPRAS(?)}",1,s->{});}
 public List<Map<String,Object>> inventario(){return cursor("{call PKG_APP_CONSULTAS.INVENTARIO(?)}",1,s->{});}
 public List<Map<String,Object>> alertas(){return cursor("{call PKG_APP_CONSULTAS.ALERTAS(?)}",1,s->{});}
 public List<Map<String,Object>> ventas(){return cursor("{call PKG_APP_CONSULTAS.VENTAS(?)}",1,s->{});}
 public List<Map<String,Object>> ventasCliente(long id){return cursor("{call PKG_APP_CONSULTAS.VENTAS_CLIENTE(?,?)}",2,s->s.setLong(1,id));}
 public List<Map<String,Object>> clientes(){return cursor("{call PKG_APP_CONSULTAS.CLIENTES(?)}",1,s->{});}
 public List<Map<String,Object>> tablas(){return cursor("{call PKG_APP_CONSULTAS.TABLAS(?)}",1,s->{});}
 public List<Map<String,Object>> procedimientos(){return cursor("{call PKG_APP_CONSULTAS.PROCEDIMIENTOS(?)}",1,s->{});}
 public List<Map<String,Object>> usuarios(){return cursor("{call PKG_APP_CONSULTAS.USUARIOS(?)}",1,s->{});}
 public List<Map<String,Object>> credenciales(String correo){return cursor("{call PKG_APP_SEGURIDAD.CREDENCIALES(?,?)}",2,s->s.setString(1,correo));}
 @Transactional public long registrarCliente(String nombre,String apellido,String telefono,String direccion,String correo,String contrasena){
  if(contrasena==null || !contrasena.matches("^(?=.*[A-Z])(?=.*[0-9]).{8,}$")) throw new IllegalArgumentException("Clave: minimo 8 caracteres, mayuscula y numero");
  String hash=encoder.encode(contrasena);
  return ejecutarId("{call pkg_usuario.registrar_cliente(?,?,?,?,?,?,?)}",7,st->{
   st.setString(1,nombre);st.setString(2,apellido);st.setString(3,telefono);st.setString(4,direccion);st.setString(5,correo);st.setString(6,hash);
  });}
 @Transactional public void desactivarUsuario(long id){ejecutar("{call pkg_usuario.desactivar(?)}",st->st.setLong(1,id));}
 public List<Map<String,Object>> resumen(){return cursor("{call PKG_APP_CONSULTAS.RESUMEN(?)}",1,s->{});}
 private List<Map<String,Object>> reporte(String procedimiento,Long cliente,int dias){
  return cursor("{call PKG_APP_REPORTES."+procedimiento+"(?,?,?)}",3,s->{
   if(cliente==null)s.setNull(1,Types.NUMERIC);else s.setLong(1,cliente);s.setInt(2,dias);
  });
 }
 public List<Map<String,Object>> reporteCategorias(Long cliente,int dias){return reporte("POR_CATEGORIA",cliente,dias);}
 public List<Map<String,Object>> reporteProductos(Long cliente,int dias){return reporte("POR_PRODUCTO",cliente,dias);}
 public List<Map<String,Object>> reporteMeses(Long cliente,int dias){return reporte("POR_MES",cliente,dias);}
 public long idUsuario(String correo){return ejecutarId("{call PKG_APP_SEGURIDAD.ID_USUARIO(?,?)}",2,s->s.setString(1,correo));}
 public void verificarPropiedad(long venta,long cliente){ejecutar("{call PKG_APP_SEGURIDAD.VERIFICAR_PROPIEDAD(?,?)}",s->{s.setLong(1,venta);s.setLong(2,cliente);});}
 private List<Map<String,Object>> cursor(String llamada,int pos,Bind bind){return jdbc.execute((ConnectionCallback<List<Map<String,Object>>>)con -> {
   try(CallableStatement st=con.prepareCall(llamada)){
    bind.set(st);st.registerOutParameter(pos,oracle.jdbc.OracleTypes.CURSOR);st.execute();
    try(java.sql.ResultSet rs=(java.sql.ResultSet)st.getObject(pos)){
     java.sql.ResultSetMetaData md=rs.getMetaData();
     List<Map<String,Object>> filas=new java.util.ArrayList<>();
     while(rs.next()){
      Map<String,Object> fila=new java.util.LinkedHashMap<>();
      for(int i=1;i<=md.getColumnCount();i++)fila.put(md.getColumnLabel(i).toUpperCase(java.util.Locale.ROOT),rs.getObject(i));
      filas.add(fila);
     }
     return filas;
    }
   }
  });}
 private interface Bind {void set(CallableStatement st) throws java.sql.SQLException;}
 private void ejecutar(String sql,Bind bind){jdbc.execute((ConnectionCallback<Void>)c -> {
  try(CallableStatement st=c.prepareCall(sql)){bind.set(st);st.execute();return null;}
 });}
 private long ejecutarId(String sql,int pos,Bind bind){return jdbc.execute((ConnectionCallback<Long>)c -> {
  try(CallableStatement st=c.prepareCall(sql)){bind.set(st);st.registerOutParameter(pos,Types.NUMERIC);st.execute();return st.getLong(pos);}
 });}
 @Transactional public long crearProducto(String codigo,String nombre,long categoria,String marca,BigDecimal precio,String desc){
  return ejecutarId("{call pkg_producto.crear(?,?,?,?,?,?,?)}",7,s -> {
    s.setString(1,codigo);s.setString(2,nombre);s.setLong(3,categoria);s.setString(4,marca);s.setBigDecimal(5,precio);s.setString(6,desc);
  });}
 @Transactional public void actualizarProducto(long id,String nombre,long categoria,String marca,BigDecimal precio,String descripcion){
  ejecutar("{call pkg_producto.actualizar(?,?,?,?,?,?)}",s -> {s.setLong(1,id);s.setString(2,nombre);s.setLong(3,categoria);s.setString(4,marca);s.setBigDecimal(5,precio);s.setString(6,descripcion);});}
 @Transactional public void eliminarProducto(long id){ejecutar("{call pkg_producto.eliminar(?)}",s -> s.setLong(1,id));}
 @Transactional public void desactivarProducto(long id){ejecutar("{call pkg_producto.desactivar(?)}",s -> s.setLong(1,id));}
 @Transactional public long crearCategoria(String nombre,String descripcion){
  return ejecutarId("{call pkg_categoria.crear(?,?,?)}",3,s -> {s.setString(1,nombre);s.setString(2,descripcion);});}
 @Transactional public void asociarSuministro(long proveedor,long variante,BigDecimal costo){
  ejecutar("{call pkg_suministro.asociar(?,?,?)}",s -> {s.setLong(1,proveedor);s.setLong(2,variante);s.setBigDecimal(3,costo);});}
 @Transactional public long crearProveedor(String nit,String nombre,String correo,String telefono,String direccion){
  return ejecutarId("{call pkg_proveedor.crear(?,?,?,?,?,?)}",6,s -> {
   s.setString(1,nit);s.setString(2,nombre);s.setString(3,correo);s.setString(4,telefono);s.setString(5,direccion);
  });}
 @Transactional public void actualizarProveedor(long id,String nombre,String correo,String telefono,String direccion){
  ejecutar("{call pkg_proveedor.actualizar(?,?,?,?,?)}",s -> {s.setLong(1,id);s.setString(2,nombre);s.setString(3,correo);s.setString(4,telefono);s.setString(5,direccion);});}
 @Transactional public void desactivarProveedor(long id){ejecutar("{call pkg_proveedor.desactivar(?)}",s -> s.setLong(1,id));}
 @Transactional public void eliminarProveedor(long id){ejecutar("{call pkg_proveedor.eliminar(?)}",s -> s.setLong(1,id));}
 @Transactional public long crearVariante(long producto,String sku,String talla,String color,BigDecimal precio,int minimo){
  return ejecutarId("{call pkg_variante.crear(?,?,?,?,?,?,?)}",7,s -> {
   s.setLong(1,producto);s.setString(2,sku);s.setString(3,talla);s.setString(4,color);s.setBigDecimal(5,precio);s.setInt(6,minimo);
  });}
 @Transactional public long crearCompra(long proveedor){return ejecutarId("{call pkg_compra.crear(?,?)}",2,s -> s.setLong(1,proveedor));}
 @Transactional public void detalleCompra(long compra,long variante,int cant,BigDecimal costo){ejecutar("{call pkg_compra.agregar_detalle(?,?,?,?)}",s -> {s.setLong(1,compra);s.setLong(2,variante);s.setInt(3,cant);s.setBigDecimal(4,costo);});}
 @Transactional public void aprobarCompra(long compra){ejecutar("{call pkg_compra.aprobar(?)}",s -> s.setLong(1,compra));}
 @Transactional public long crearVenta(long cliente,Long vendedor,String direccion){
  return ejecutarId("{call pkg_venta.crear(?,?,?,?)}",4,s -> {s.setLong(1,cliente);if(vendedor==null)s.setNull(2,Types.NUMERIC);else s.setLong(2,vendedor);s.setString(3,direccion);});}
 @Transactional public void detalleVenta(long venta,long variante,int cant){ejecutar("{call pkg_venta.agregar_detalle(?,?,?)}",s -> {s.setLong(1,venta);s.setLong(2,variante);s.setInt(3,cant);});}
 @Transactional public void confirmarVenta(long venta){ejecutar("{call pkg_venta.confirmar(?)}",s -> s.setLong(1,venta));}
 @Transactional public long registrarPago(long venta,BigDecimal monto,String metodo,String estado){
  return ejecutarId("{call pkg_venta.registrar_pago(?,?,?,?,?)}",5,s -> {s.setLong(1,venta);s.setBigDecimal(2,monto);s.setString(3,metodo);s.setString(4,estado);});}
 @Transactional public void cambiarEstadoVenta(long venta,String estado){ejecutar("{call pkg_venta.cambiar_estado(?,?)}",s -> {s.setLong(1,venta);s.setString(2,estado);});}
}
