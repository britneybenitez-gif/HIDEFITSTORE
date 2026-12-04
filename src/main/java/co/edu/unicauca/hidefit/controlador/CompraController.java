package co.edu.unicauca.hidefit.controlador;

import co.edu.unicauca.hidefit.servicio.AbastecimientoService;
import java.math.BigDecimal;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

/** Rutas MVC del módulo Compra; la persistencia se delega al servicio. */
@Controller
public class CompraController {
 private final AbastecimientoService svc;
 public CompraController(AbastecimientoService svc) { this.svc=svc; }

 @GetMapping("/admin/compras")
 public String compras(Model m){m.addAttribute("compras",svc.compras());m.addAttribute("proveedores",svc.proveedores());m.addAttribute("variantes",svc.catalogo());return "administrador/compras";}

 @PostMapping("/admin/compras")
 public String crearCompra(@RequestParam long proveedor){svc.crearCompra(proveedor);return "redirect:/admin/compras";}

 @PostMapping("/admin/compras/{id}/detalle")
 public String detalleCompra(@PathVariable long id,@RequestParam long variante,@RequestParam int cantidad,@RequestParam BigDecimal costo){
  svc.detalleCompra(id,variante,cantidad,costo);return "redirect:/admin/compras";
 }

 @PostMapping("/admin/compras/{id}/aprobar")
 public String aprobarCompra(@PathVariable long id){svc.aprobarCompra(id);return "redirect:/admin/compras";}
}
