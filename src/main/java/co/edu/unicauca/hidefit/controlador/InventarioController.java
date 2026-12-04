package co.edu.unicauca.hidefit.controlador;

import co.edu.unicauca.hidefit.servicio.InventarioService;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

/** Rutas MVC del módulo Inventario; la persistencia se delega al servicio. */
@Controller
public class InventarioController {
 private final InventarioService svc;
 public InventarioController(InventarioService svc) { this.svc=svc; }

 @GetMapping("/admin/inventario")
 public String inventario(Model m){m.addAttribute("existencias",svc.inventario());m.addAttribute("alertas",svc.alertas());return "administrador/inventario";}
}
