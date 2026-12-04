package co.edu.unicauca.hidefit.servicio;

import co.edu.unicauca.hidefit.repositorio.HideFitRepository;
import java.math.BigDecimal;
import java.util.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** Coordina operaciones del módulo Venta; las reglas SQL permanecen en Oracle. */
@Service
public class VentaService {
 private final HideFitRepository repo;
 public VentaService(HideFitRepository repo) { this.repo=repo; }

 public void aprobarSolicitudPago(long pago) {
  repo.aprobarSolicitudPago(pago);
 }

 public void cambiarEstadoVenta(long venta,String estado) {
  repo.cambiarEstadoVenta(venta, estado);
 }

 public List<Map<String,Object>> catalogo() {
  return repo.catalogo();
 }

 public List<Map<String,Object>> clientes() {
  return repo.clientes();
 }

 public long crearVenta(long cliente,Long vendedor,String direccion) {
  return repo.crearVenta(cliente, vendedor, direccion);
 }

 public long idUsuario(String correo) {
  return repo.idUsuario(correo);
 }

 public List<Map<String,Object>> pagosPendientes() {
  return repo.pagosPendientes();
 }

 public long registrarPago(long venta,BigDecimal monto,String metodo,String estado) {
  return repo.registrarPago(venta, monto, metodo, estado);
 }

 public List<Map<String,Object>> ventas() {
  return repo.ventas();
 }

 public List<Map<String,Object>> ventasVendedor(long id) {
  return repo.ventasVendedor(id);
 }

 @Transactional
 public void agregarDetalleVendedor(long venta,String correo,long variante,int cantidad) {
  repo.verificarVendedor(venta,repo.idUsuario(correo));
  repo.detalleVenta(venta,variante,cantidad);
 }
 @Transactional
 public void confirmarVentaVendedor(long venta,String correo) {
  repo.verificarVendedor(venta,repo.idUsuario(correo));
  repo.confirmarVenta(venta);
 }
}
