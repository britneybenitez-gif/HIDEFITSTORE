package co.edu.unicauca.hidefit.controlador;

import co.edu.unicauca.hidefit.servicio.CatalogoService;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

/** Rutas MVC del módulo Catalogo; la persistencia se delega al servicio. */
@Controller
public class CatalogoController {
 private final CatalogoService svc;
 public CatalogoController(CatalogoService svc) { this.svc=svc; }

 @GetMapping("/catalogo")
 public String catalogo(Model m){m.addAttribute("variantes",svc.catalogo());return "comun/catalogo";}
}
