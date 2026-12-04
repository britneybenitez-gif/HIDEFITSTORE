package co.edu.unicauca.hidefit.controlador;

import co.edu.unicauca.hidefit.servicio.VentaService;
import java.security.Principal;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

/** Rutas MVC del módulo Vendedor; la persistencia se delega al servicio. */
@Controller
public class VendedorController {
 private final VentaService svc;
 public VendedorController(VentaService svc) { this.svc=svc; }

 @GetMapping("/vendedor/ventas")
 public String vendedor(Model m,Principal principal){m.addAttribute("ventas",svc.ventasVendedor(svc.idUsuario(principal.getName())));m.addAttribute("clientes",svc.clientes());m.addAttribute("variantes",svc.catalogo());return "vendedor/ventas";}

 @PostMapping("/vendedor/ventas")
 public String ventaVendedor(@RequestParam long cliente,@RequestParam String direccion,Principal principal){
  svc.crearVenta(cliente,svc.idUsuario(principal.getName()),direccion);
  return "redirect:/vendedor/ventas";
 }

 @PostMapping("/vendedor/ventas/{id}/detalle")
 public String detalleVendedor(@PathVariable long id,@RequestParam long variante,@RequestParam int cantidad,Principal principal){
  svc.agregarDetalleVendedor(id,principal.getName(),variante,cantidad);return "redirect:/vendedor/ventas";
 }

 @PostMapping("/vendedor/ventas/{id}/confirmar")
 public String confirmarVendedor(@PathVariable long id,Principal principal){svc.confirmarVentaVendedor(id,principal.getName());return "redirect:/vendedor/ventas";}
}
