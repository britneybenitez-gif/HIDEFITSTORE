package co.edu.unicauca.hidefit.controlador;

import co.edu.unicauca.hidefit.servicio.UsuarioService;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.*;

/** Rutas MVC del módulo Acceso; la persistencia se delega al servicio. */
@Controller
public class AccesoController {
 private final UsuarioService svc;
 public AccesoController(UsuarioService svc) { this.svc=svc; }

 @GetMapping("/")
 public String inicio(){return "redirect:/dashboard";}

 @GetMapping("/login")
 public String login(){return "autenticacion/login";}

 @GetMapping("/registro")
 public String registro(){return "autenticacion/registro";}

 @PostMapping("/registro")
 public String registrar(@RequestParam String nombres,@RequestParam String apellidos,@RequestParam String telefono,@RequestParam String direccion,@RequestParam String correo,@RequestParam String contrasena){
  svc.registrarCliente(nombres,apellidos,telefono,direccion,correo,contrasena);return "redirect:/login?registrado";}
}
