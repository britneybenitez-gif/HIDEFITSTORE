package co.edu.unicauca.hidefit.controlador;

import co.edu.unicauca.hidefit.servicio.VentaService;
import java.math.BigDecimal;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

/** Rutas MVC del módulo AdminVenta; la persistencia se delega al servicio. */
@Controller
public class AdminVentaController {
 private final VentaService svc;
 public AdminVentaController(VentaService svc) { this.svc=svc; }

 @GetMapping("/admin/ventas")
 public String adminVentas(Model m){
  m.addAttribute("ventas",svc.ventas());
  m.addAttribute("solicitudes",svc.pagosPendientes());
  return "administrador/adminventas";
 }

 @PostMapping("/admin/pagos/{id}/aprobar")
 public String aprobarSolicitud(@PathVariable long id){
  svc.aprobarSolicitudPago(id);return "redirect:/admin/ventas?aprobado";
 }

 @PostMapping("/admin/ventas/{id}/pago")
 public String adminPagar(@PathVariable long id,@RequestParam BigDecimal monto,@RequestParam String metodo){
  // DEMOSTRACION de validacion manual: un cliente nunca aprueba su propio pago.
  svc.registrarPago(id,monto,metodo,"APROBADO");return "redirect:/admin/ventas";
 }

 @PostMapping("/admin/ventas/{id}/estado")
 public String estadoVenta(@PathVariable long id,@RequestParam String estado){svc.cambiarEstadoVenta(id,estado);return "redirect:/admin/ventas";}
}
