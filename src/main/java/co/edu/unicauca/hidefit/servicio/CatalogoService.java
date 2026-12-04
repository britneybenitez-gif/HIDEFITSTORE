package co.edu.unicauca.hidefit.servicio;

import co.edu.unicauca.hidefit.repositorio.HideFitRepository;
import java.math.BigDecimal;
import java.util.*;
import org.springframework.stereotype.Service;

/** Coordina operaciones del módulo Catalogo; las reglas SQL permanecen en Oracle. */
@Service
public class CatalogoService {
 private final HideFitRepository repo;
 public CatalogoService(HideFitRepository repo) { this.repo=repo; }

 public void actualizarCategoria(long id,String nombre,String descripcion) {
  if(nombre.isBlank()) throw new IllegalArgumentException("Nombre obligatorio");
  nombre=nombre.trim();
  repo.actualizarCategoria(id, nombre, descripcion);
 }

 public void actualizarProducto(long id,String nombre,long categoria,String marca,BigDecimal precio,String descripcion) {
  repo.actualizarProducto(id, nombre, categoria, marca, precio, descripcion);
 }

 public void actualizarVariante(long id,String talla,String color,BigDecimal precio,int minimo) {
  if(talla.isBlank() || color.isBlank()) throw new IllegalArgumentException("Talla y color obligatorios");
  talla=talla.trim(); color=color.trim();
  repo.actualizarVariante(id, talla, color, precio, minimo);
 }

 public List<Map<String,Object>> catalogo() {
  return repo.catalogo();
 }

 public List<Map<String,Object>> categorias() {
  return repo.categorias();
 }

 public long crearCategoria(String nombre,String descripcion) {
  return repo.crearCategoria(nombre, descripcion);
 }

 public long crearProducto(String codigo,String nombre,long categoria,String marca,BigDecimal precio,String desc) {
  return repo.crearProducto(codigo, nombre, categoria, marca, precio, desc);
 }

 public long crearVariante(long producto,String sku,String talla,String color,BigDecimal precio,int minimo) {
  return repo.crearVariante(producto, sku, talla, color, precio, minimo);
 }

 public void desactivarProducto(long id) {
  repo.desactivarProducto(id);
 }

 public void desactivarVariante(long id) {
  repo.desactivarVariante(id);
 }

 public void eliminarCategoria(long id) {
  repo.eliminarCategoria(id);
 }

 public void eliminarProducto(long id) {
  repo.eliminarProducto(id);
 }

 public void eliminarVariante(long id) {
  repo.eliminarVariante(id);
 }

 public List<Map<String,Object>> productos() {
  return repo.productos();
 }

 public List<Map<String,Object>> variantesAdministracion() {
  return repo.variantesAdministracion();
 }
}
