package co.edu.unicauca.hidefit.controlador;

import co.edu.unicauca.hidefit.servicio.ReporteService;
import java.security.Principal;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

/** Rutas MVC del módulo Reporte; la persistencia se delega al servicio. */
@Controller
public class ReporteController {
 private final ReporteService svc;
 public ReporteController(ReporteService svc) { this.svc=svc; }

 @GetMapping("/cliente/reportes")
 public String reportes(@RequestParam(defaultValue="0") int dias,Model m,Principal principal){
  var datos=svc.consultarReportes(principal.getName(),dias);
  m.addAttribute("dias",datos.dias());
  m.addAttribute("totalHistorico",datos.totalHistorico());
  m.addAttribute("categoriasReporte",datos.categorias());
  m.addAttribute("productosReporte",datos.productos());
  m.addAttribute("mesesReporte",datos.meses());
  return "cliente/reportes";
 }
}
