package co.edu.unicauca.hidefit.controlador;

import co.edu.unicauca.hidefit.servicio.AbastecimientoService;
import java.math.BigDecimal;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

/** Rutas MVC del módulo Proveedor; la persistencia se delega al servicio. */
@Controller
public class ProveedorController {
 private final AbastecimientoService svc;
 public ProveedorController(AbastecimientoService svc) { this.svc=svc; }

 @GetMapping("/admin/proveedores")
 public String proveedores(Model m){m.addAttribute("proveedores",svc.proveedoresConTotales());m.addAttribute("variantes",svc.catalogo());m.addAttribute("suministros",svc.suministros());return "administrador/proveedores";}

 @PostMapping("/admin/proveedores")
 public String crearProveedor(@RequestParam String nit,@RequestParam String nombre,@RequestParam String correo,@RequestParam String telefono,@RequestParam String direccion){
  svc.crearProveedor(nit,nombre,correo,telefono,direccion);return "redirect:/admin/proveedores";
 }

 @PostMapping("/admin/proveedores/{id}/actualizar")
 public String actualizarProveedor(@PathVariable long id,@RequestParam String nombre,@RequestParam String correo,@RequestParam String telefono,@RequestParam String direccion){
  svc.actualizarProveedor(id,nombre,correo,telefono,direccion);return "redirect:/admin/proveedores";}

 @PostMapping("/admin/proveedores/{id}/desactivar")
 public String desactivarProveedor(@PathVariable long id){svc.desactivarProveedor(id);return "redirect:/admin/proveedores";}

 @PostMapping("/admin/proveedores/{id}/eliminar")
 public String eliminarProveedor(@PathVariable long id){svc.eliminarProveedor(id);return "redirect:/admin/proveedores";}

 @PostMapping("/admin/suministros")
 public String crearSuministro(@RequestParam long proveedor,@RequestParam long variante,@RequestParam BigDecimal costo){
  svc.asociarSuministro(proveedor,variante,costo);return "redirect:/admin/proveedores";}

 @PostMapping("/admin/proveedores/actualizar")
 public String actualizarProveedorSeleccionado(@RequestParam long id,@RequestParam String nombre,@RequestParam String correo,@RequestParam String telefono,@RequestParam String direccion) {
  return actualizarProveedor(id,nombre,correo,telefono,direccion);
 }
 @PostMapping("/admin/proveedores/desactivar")
 public String desactivarProveedorSeleccionado(@RequestParam long id) { return desactivarProveedor(id); }
 @PostMapping("/admin/proveedores/eliminar")
 public String eliminarProveedorSeleccionado(@RequestParam long id) { return eliminarProveedor(id); }
}
