package co.edu.unicauca.hidefit.controlador;

import co.edu.unicauca.hidefit.servicio.DashboardService;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

/** Rutas MVC del módulo Dashboard; la persistencia se delega al servicio. */
@Controller
public class DashboardController {
 private final DashboardService svc;
 public DashboardController(DashboardService svc) { this.svc=svc; }

 @GetMapping("/dashboard")
 public String dashboard(Model m,Authentication auth){
  m.addAttribute("correo",auth.getName());
  m.addAttribute("rol",auth.getAuthorities().iterator().next().getAuthority());
  if(auth.getAuthorities().stream().anyMatch(x->x.getAuthority().equals("ROLE_ADMINISTRADOR"))) {
   m.addAttribute("resumen",svc.resumen());
   m.addAttribute("clientesTotal",svc.clientes().size());
   m.addAttribute("ventasRecientes",svc.ventas().stream().limit(5).toList());
   m.addAttribute("categoriasReporte",svc.reporteCategorias(null,0));
   m.addAttribute("mesesReporte",svc.reporteMeses(null,180));
  }
  return "comun/dashboard";
 }
}
