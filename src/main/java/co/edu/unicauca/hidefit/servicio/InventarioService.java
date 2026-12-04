package co.edu.unicauca.hidefit.servicio;

import co.edu.unicauca.hidefit.repositorio.HideFitRepository;
import java.util.*;
import org.springframework.stereotype.Service;

/** Coordina operaciones del módulo Inventario; las reglas SQL permanecen en Oracle. */
@Service
public class InventarioService {
 private final HideFitRepository repo;
 public InventarioService(HideFitRepository repo) { this.repo=repo; }

 public List<Map<String,Object>> alertas() {
  return repo.alertas();
 }

 public List<Map<String,Object>> inventario() {
  return repo.inventario();
 }

 public List<Map<String,Object>> procedimientos() {
  return repo.procedimientos();
 }

 public List<Map<String,Object>> tablas() {
  return repo.tablas();
 }
}
