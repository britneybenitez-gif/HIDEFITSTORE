package co.edu.unicauca.hidefit.controlador;

import co.edu.unicauca.hidefit.servicio.InventarioService;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

/** Rutas MVC del módulo Diccionario; la persistencia se delega al servicio. */
@Controller
public class DiccionarioController {
 private final InventarioService svc;
 public DiccionarioController(InventarioService svc) { this.svc=svc; }

 @GetMapping("/admin/diccionario")
 public String diccionario(Model m){m.addAttribute("tablas",svc.tablas());m.addAttribute("procedimientos",svc.procedimientos());return "administrador/diccionario";}
}
