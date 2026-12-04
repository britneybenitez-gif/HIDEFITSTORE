package co.edu.unicauca.hidefit.servicio;

import co.edu.unicauca.hidefit.repositorio.HideFitRepository;
import co.edu.unicauca.hidefit.dto.ReportesClienteVista;
import java.util.*;
import org.springframework.stereotype.Service;

/** Coordina operaciones del módulo Reporte; las reglas SQL permanecen en Oracle. */
@Service
public class ReporteService {
 private final HideFitRepository repo;
 public ReporteService(HideFitRepository repo) { this.repo=repo; }

 public long idUsuario(String correo) {
  return repo.idUsuario(correo);
 }

 public List<Map<String,Object>> reporteCategorias(Long cliente,int dias) {
  return repo.reporteCategorias(cliente, dias);
 }

 public List<Map<String,Object>> reporteMeses(Long cliente,int dias) {
  return repo.reporteMeses(cliente, dias);
 }

 public ReportesClienteVista consultarReportes(String correo,int dias) {
  if(dias!=0 && dias!=30 && dias!=90 && dias!=180 && dias!=365) dias=0;
  long cliente=repo.idUsuario(correo);
  return new ReportesClienteVista(dias,repo.totalComprasCliente(cliente),repo.reporteCategorias(cliente,dias),
      repo.reporteProductos(cliente,dias),repo.reporteMeses(cliente,dias));
 }
}
