package co.edu.unicauca.hidefit.servicio;

import co.edu.unicauca.hidefit.repositorio.HideFitRepository;
import java.util.*;
import org.springframework.stereotype.Service;

/** Coordina operaciones del módulo Dashboard; las reglas SQL permanecen en Oracle. */
@Service
public class DashboardService {
 private final HideFitRepository repo;
 public DashboardService(HideFitRepository repo) { this.repo=repo; }

 public List<Map<String,Object>> clientes() {
  return repo.clientes();
 }

 public List<Map<String,Object>> reporteCategorias(Long cliente,int dias) {
  return repo.reporteCategorias(cliente, dias);
 }

 public List<Map<String,Object>> reporteMeses(Long cliente,int dias) {
  return repo.reporteMeses(cliente, dias);
 }

 public List<Map<String,Object>> resumen() {
  return repo.resumen();
 }

 public List<Map<String,Object>> ventas() {
  return repo.ventas();
 }
}
