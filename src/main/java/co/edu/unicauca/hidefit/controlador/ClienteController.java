package co.edu.unicauca.hidefit.controlador;

import co.edu.unicauca.hidefit.servicio.ClienteService;
import java.security.Principal;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

/** Rutas MVC del módulo Cliente; la persistencia se delega al servicio. */
@Controller
public class ClienteController {
 private final ClienteService svc;
 public ClienteController(ClienteService svc) { this.svc=svc; }

 @GetMapping("/cliente/pedidos")
 public String pedidos(Model m,Principal principal){
  long cliente=svc.idUsuario(principal.getName());
  m.addAttribute("pedidos",svc.pedidosConPagos(cliente));
  return "cliente/pedidos";
 }

 @GetMapping("/cliente/carrito")
 public String carrito(Model m,Principal principal){
  var datos=svc.consultarCarrito(principal.getName());
  m.addAttribute("carrito",datos.carrito());
  m.addAttribute("stockValido",datos.stockValido());
  m.addAttribute("detalles",datos.detalles());
  return "cliente/carrito";
 }

 @PostMapping("/cliente/carrito/agregar")
 public String agregarProductoCarrito(@RequestParam long variante,@RequestParam int cantidad,Principal principal){
  long cliente=svc.idUsuario(principal.getName());
  svc.agregarCarritoAtomico(cliente,variante,cantidad);
  return "redirect:/cliente/carrito?agregado";
 }

 @PostMapping("/cliente/carrito/{id}/cantidad")
 public String cantidadCarrito(@PathVariable long id,@RequestParam long linea,@RequestParam int cantidad,Principal principal){
  svc.cambiarCantidad(id,svc.idUsuario(principal.getName()),linea,cantidad);
  return "redirect:/cliente/carrito?actualizado";
 }

 @PostMapping("/cliente/carrito/{id}/quitar")
 public String quitarCarrito(@PathVariable long id,@RequestParam long linea,Principal principal){
  svc.quitarDelCarrito(id,svc.idUsuario(principal.getName()),linea);
  return "redirect:/cliente/carrito?quitado";
 }

 @GetMapping("/cliente/checkout")
 public String checkout(Model m,Principal principal){
  var activo=svc.prepararCheckout(principal.getName());
  if(activo.isEmpty()) return "redirect:/cliente/carrito";
  var datos=activo.get();
  if(datos.detalles().isEmpty()) return "redirect:/cliente/carrito?vacio";
  m.addAttribute("pedido",datos.carrito());
  m.addAttribute("detalles",datos.detalles());
  return "cliente/checkout";
 }

 @PostMapping("/cliente/checkout/{id}/confirmar")
 public String confirmarCheckout(@PathVariable long id,@RequestParam String direccion,Principal principal){
  svc.confirmarEnvio(id,svc.idUsuario(principal.getName()),direccion);
  return "redirect:/cliente/checkout/"+id+"/pago";
 }

 @GetMapping("/cliente/checkout/{id}/pago")
 public String elegirPago(@PathVariable long id,Model m,Principal principal){
  var datos=svc.consultarPago(principal.getName(),id);
  m.addAttribute("pedido",datos.pedido());
  m.addAttribute("detalles",datos.detalles());
  m.addAttribute("pagos",datos.pagos());
  m.addAttribute("solicitudPendiente",datos.solicitudPendiente());
  return "cliente/pago";
 }

 @PostMapping("/cliente/checkout/{id}/pago")
 public String solicitarPago(@PathVariable long id,@RequestParam String metodo,Principal principal){
  svc.solicitarPago(id,svc.idUsuario(principal.getName()),metodo);
  return "redirect:/cliente/checkout/"+id+"/pago?enviado";
 }
}
