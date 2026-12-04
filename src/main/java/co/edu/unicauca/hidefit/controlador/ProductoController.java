package co.edu.unicauca.hidefit.controlador;

import co.edu.unicauca.hidefit.servicio.CatalogoService;
import java.math.BigDecimal;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

/** Rutas MVC del módulo Producto; la persistencia se delega al servicio. */
@Controller
public class ProductoController {
 private final CatalogoService svc;
 public ProductoController(CatalogoService svc) { this.svc=svc; }

 @GetMapping("/admin/productos")
 public String productos(Model m){m.addAttribute("productos",svc.productos());m.addAttribute("categorias",svc.categorias());m.addAttribute("variantes",svc.variantesAdministracion());return "administrador/productos";}

 @PostMapping("/admin/categorias")
 public String crearCategoria(@RequestParam String nombre,@RequestParam(defaultValue="") String descripcion){
  svc.crearCategoria(nombre,descripcion);return "redirect:/admin/productos";}

 @PostMapping("/admin/categorias/{id}/actualizar")
 public String actualizarCategoria(@PathVariable long id,@RequestParam String nombre,@RequestParam(defaultValue="") String descripcion){
  svc.actualizarCategoria(id,nombre,descripcion);return "redirect:/admin/productos#crear-categoria";
 }

 @PostMapping("/admin/categorias/{id}/eliminar")
 public String eliminarCategoria(@PathVariable long id){
  svc.eliminarCategoria(id);return "redirect:/admin/productos#crear-categoria";
 }

 @PostMapping("/admin/productos")
 public String crearProducto(@RequestParam String codigo,@RequestParam String nombre,@RequestParam long categoria,@RequestParam String marca,@RequestParam BigDecimal precio,@RequestParam(defaultValue="") String descripcion){
  svc.crearProducto(codigo,nombre,categoria,marca,precio,descripcion);return "redirect:/admin/productos";
 }

 @PostMapping("/admin/productos/{id}/desactivar")
 public String desactivarProducto(@PathVariable long id){svc.desactivarProducto(id);return "redirect:/admin/productos";}

 @PostMapping("/admin/productos/{id}/actualizar")
 public String actualizarProducto(@PathVariable long id,@RequestParam String nombre,@RequestParam long categoria,@RequestParam String marca,@RequestParam BigDecimal precio,@RequestParam(defaultValue="") String descripcion){
  svc.actualizarProducto(id,nombre,categoria,marca,precio,descripcion);return "redirect:/admin/productos";}

 @PostMapping("/admin/productos/{id}/eliminar")
 public String eliminarProducto(@PathVariable long id){svc.eliminarProducto(id);return "redirect:/admin/productos";}

 @PostMapping("/admin/variantes")
 public String crearVariante(@RequestParam long producto,@RequestParam String sku,@RequestParam String talla,@RequestParam String color,@RequestParam BigDecimal precio,@RequestParam int minimo){
  svc.crearVariante(producto,sku,talla,color,precio,minimo);return "redirect:/admin/productos";
 }

 @PostMapping("/admin/variantes/{id}/actualizar")
 public String actualizarVariante(@PathVariable long id,@RequestParam String talla,@RequestParam String color,@RequestParam BigDecimal precio,@RequestParam int minimo){
  svc.actualizarVariante(id,talla,color,precio,minimo);return "redirect:/admin/productos#lista-variantes";
 }

 @PostMapping("/admin/variantes/{id}/eliminar")
 public String eliminarVariante(@PathVariable long id){
  svc.eliminarVariante(id);return "redirect:/admin/productos#lista-variantes";
 }

 @PostMapping("/admin/variantes/{id}/desactivar")
 public String desactivarVariante(@PathVariable long id){
  svc.desactivarVariante(id);return "redirect:/admin/productos#lista-variantes";
 }

 @PostMapping("/admin/productos/actualizar")
 public String actualizarProductoSeleccionado(@RequestParam long id, @RequestParam String nombre, @RequestParam long categoria, @RequestParam String marca, @RequestParam BigDecimal precio, @RequestParam(defaultValue="") String descripcion) {
  return actualizarProducto(id,nombre,categoria,marca,precio,descripcion);
 }
}
