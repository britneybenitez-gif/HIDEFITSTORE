package co.edu.unicauca.hidefit.controlador;

import co.edu.unicauca.hidefit.servicio.UsuarioService;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

/** Rutas MVC del módulo Usuario; la persistencia se delega al servicio. */
@Controller
public class UsuarioController {
 private final UsuarioService svc;
 public UsuarioController(UsuarioService svc) { this.svc=svc; }

 @GetMapping("/admin/usuarios")
 public String adminUsuarios(Model m){m.addAttribute("usuarios",svc.usuarios());return "administrador/usuarios";}

 @PostMapping("/admin/usuarios/{id}/desactivar")
 public String desactivarUsuario(@PathVariable long id){svc.desactivarUsuario(id);return "redirect:/admin/usuarios";}
}
