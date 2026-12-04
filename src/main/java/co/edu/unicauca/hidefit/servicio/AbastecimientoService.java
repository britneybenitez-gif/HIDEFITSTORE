package co.edu.unicauca.hidefit.servicio;

import co.edu.unicauca.hidefit.repositorio.HideFitRepository;
import java.math.BigDecimal;
import java.util.*;
import org.springframework.stereotype.Service;

/** Coordina operaciones del módulo Abastecimiento; las reglas SQL permanecen en Oracle. */
@Service
public class AbastecimientoService {
 private final HideFitRepository repo;
 public AbastecimientoService(HideFitRepository repo) { this.repo=repo; }

 public void actualizarProveedor(long id,String nombre,String correo,String telefono,String direccion) {
  repo.actualizarProveedor(id, nombre, correo, telefono, direccion);
 }

 public void aprobarCompra(long compra) {
  repo.aprobarCompra(compra);
 }

 public void asociarSuministro(long proveedor,long variante,BigDecimal costo) {
  repo.asociarSuministro(proveedor, variante, costo);
 }

 public List<Map<String,Object>> catalogo() {
  return repo.catalogo();
 }

 public List<Map<String,Object>> compras() {
  return repo.compras();
 }

 public long crearCompra(long proveedor) {
  return repo.crearCompra(proveedor);
 }

 public long crearProveedor(String nit,String nombre,String correo,String telefono,String direccion) {
  return repo.crearProveedor(nit, nombre, correo, telefono, direccion);
 }

 public void desactivarProveedor(long id) {
  repo.desactivarProveedor(id);
 }

 public void detalleCompra(long compra,long variante,int cant,BigDecimal costo) {
  repo.detalleCompra(compra, variante, cant, costo);
 }

 public void eliminarProveedor(long id) {
  repo.eliminarProveedor(id);
 }

 public List<Map<String,Object>> proveedores() {
  return repo.proveedores();
 }

 public List<Map<String,Object>> suministros() {
  return repo.suministros();
 }

 public List<Map<String,Object>> proveedoresConTotales() {
  return repo.proveedores().stream().map(p -> {
   Map<String,Object> fila=new LinkedHashMap<>(p);
   fila.put("TOTAL_COMPRAS",repo.totalComprasProveedor(((Number)p.get("ID_PROVEEDOR")).longValue()));
   return fila;
  }).toList();
 }
}
