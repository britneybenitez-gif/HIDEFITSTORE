package co.edu.unicauca.hidefit.servicio;

import co.edu.unicauca.hidefit.repositorio.HideFitRepository;
import co.edu.unicauca.hidefit.dto.CarritoVista;
import co.edu.unicauca.hidefit.dto.PagoVista;
import java.util.*;
import org.springframework.stereotype.Service;
import org.springframework.security.access.AccessDeniedException;

/** Coordina operaciones del módulo Cliente; las reglas SQL permanecen en Oracle. */
@Service
public class ClienteService {
 private final HideFitRepository repo;
 public ClienteService(HideFitRepository repo) { this.repo=repo; }

 public void agregarCarritoAtomico(long cliente,long variante,int cantidad) {
  repo.agregarCarritoAtomico(cliente, variante, cantidad);
 }

 public void cambiarCantidad(long venta,long cliente,long linea,int cantidad) {
  repo.cambiarCantidad(venta, cliente, linea, cantidad);
 }

 public void confirmarEnvio(long venta,long cliente,String direccion) {
  repo.confirmarEnvio(venta, cliente, direccion);
 }

 public long idUsuario(String correo) {
  return repo.idUsuario(correo);
 }

 public void quitarDelCarrito(long venta,long cliente,long linea) {
  repo.quitarDelCarrito(venta, cliente, linea);
 }

 public long solicitarPago(long venta,long cliente,String metodo) {
  return repo.solicitarPago(venta, cliente, metodo);
 }

 public Optional<Map<String,Object>> carritoActivoUnico(long cliente) {
  return repo.carritoActivo(cliente).stream().findFirst();
 }
 public Map<String,Object> pedidoCliente(long cliente,long venta) {
  return repo.ventasCliente(cliente).stream()
    .filter(v -> ((Number)v.get("ID_VENTA")).longValue()==venta)
    .findFirst().orElseThrow(() -> new AccessDeniedException("Pedido no autorizado"));
 }
 public List<Map<String,Object>> pedidosConPagos(long cliente) {
  return repo.ventasCliente(cliente).stream().map(p -> {
   Map<String,Object> fila=new LinkedHashMap<>(p);
   fila.put("TOTAL_PAGADO",repo.totalPagadoVenta(((Number)p.get("ID_VENTA")).longValue()));
   return fila;
  }).toList();
 }

 public CarritoVista consultarCarrito(String correo) {
  long cliente=repo.idUsuario(correo);
  var activo=carritoActivoUnico(cliente);
  if(activo.isEmpty()) return new CarritoVista(null,List.of(),false);
  long venta=((Number)activo.get().get("ID_VENTA")).longValue();
  boolean stockValido=repo.validarStockVenta(venta);
  return new CarritoVista(activo.get(),repo.detallesCarrito(venta,cliente),stockValido);
 }

 public Optional<CarritoVista> prepararCheckout(String correo) {
  long cliente=repo.idUsuario(correo);
  return carritoActivoUnico(cliente).map(pedido -> {
   long venta=((Number)pedido.get("ID_VENTA")).longValue();
   // La confirmación y la validación definitiva de stock las ejecuta Oracle.
   return new CarritoVista(pedido,repo.detallesCarrito(venta,cliente),false);
  });
 }

 public PagoVista consultarPago(String correo,long venta) {
  long cliente=repo.idUsuario(correo);
  Map<String,Object> pedido=pedidoCliente(cliente,venta);
  List<Map<String,Object>> detalles=repo.detallesCarrito(venta,cliente);
  List<Map<String,Object>> pagos=repo.pagosPedido(venta,cliente);
  boolean pendiente=pagos.stream().anyMatch(p -> "PENDIENTE".equals(String.valueOf(p.get("ESTADO"))));
  return new PagoVista(pedido,detalles,pagos,pendiente);
 }
}
