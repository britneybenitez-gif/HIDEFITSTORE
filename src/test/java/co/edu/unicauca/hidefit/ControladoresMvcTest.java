package co.edu.unicauca.hidefit;
import co.edu.unicauca.hidefit.configuracion.SecurityConfig;
import co.edu.unicauca.hidefit.controlador.*;
import co.edu.unicauca.hidefit.repositorio.HideFitRepository;
import co.edu.unicauca.hidefit.servicio.*;
import java.util.List;
import java.math.BigDecimal;
import java.util.Map;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.context.annotation.Import;
import org.springframework.security.test.context.support.WithMockUser;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;
import static org.mockito.Mockito.*;
import static org.hamcrest.Matchers.containsString;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.csrf;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;
@WebMvcTest(controllers={AccesoController.class,DashboardController.class,CatalogoController.class,ClienteController.class,ReporteController.class,VendedorController.class,ProductoController.class,ProveedorController.class,CompraController.class,InventarioController.class,AdminVentaController.class,UsuarioController.class,DiccionarioController.class})
@Import({SecurityConfig.class,VisualService.class,UsuarioService.class,DashboardService.class,CatalogoService.class,ClienteService.class,ReporteService.class,VentaService.class,AbastecimientoService.class,InventarioService.class})
class ControladoresMvcTest {
 @Autowired MockMvc mvc;
 @MockitoBean HideFitRepository repo;
 @Test void loginPublico() throws Exception {mvc.perform(get("/login")).andExpect(status().isOk()).andExpect(content().string(containsString("Iniciar sesión")));}
 @Test @WithMockUser(roles="CLIENTE") void catalogoRenderizaDatos() throws Exception {
  when(repo.catalogo()).thenReturn(List.of(Map.of("ID_VARIANTE",1,"NOMBRE","Camiseta deportiva","MARCA","FitWear","SKU","CAM-001","NOMBRE_CATEGORIA","Camisetas","COLOR","Negro","TALLA","M","PRECIO",45000,"STOCK_ACTUAL",3)));
  mvc.perform(get("/catalogo")).andExpect(status().isOk()).andExpect(content().string(containsString("Camiseta deportiva"))).andExpect(content().string(containsString("/img/camiseta.webp")));
 }
 @Test @WithMockUser(username="ana@hidefit.test",roles="CLIENTE") void reportesSoloDelCliente() throws Exception {
  when(repo.idUsuario("ana@hidefit.test")).thenReturn(7L);
  when(repo.totalComprasCliente(7L)).thenReturn(new BigDecimal("250000"));
  when(repo.reporteCategorias(7L,30)).thenReturn(List.of(Map.of("CATEGORIA","Calzado","UNIDADES",2,"VALOR",100000)));
  when(repo.reporteProductos(7L,30)).thenReturn(List.of(Map.of("PRODUCTO","Zapatillas","UNIDADES",2,"VALOR",100000)));
  when(repo.reporteMeses(7L,30)).thenReturn(List.of(Map.of("PERIODO","2026-12","PEDIDOS",1,"VALOR",100000)));
  mvc.perform(get("/cliente/reportes").param("dias","30")).andExpect(status().isOk()).andExpect(content().string(containsString("Calzado")));
  verify(repo).reporteCategorias(7L,30);
  verify(repo).totalComprasCliente(7L);
 }
 @Test @WithMockUser(roles="CLIENTE") void clienteNoAccedeAdministracion() throws Exception {mvc.perform(get("/admin/productos")).andExpect(status().isForbidden());}

 @Test @WithMockUser(roles="ADMINISTRADOR") void actualizarCategoria() throws Exception {
  mvc.perform(post("/admin/categorias/8/actualizar").with(csrf()).param("nombre","Calzado nuevo").param("descripcion","Prueba"))
   .andExpect(status().is3xxRedirection()).andExpect(redirectedUrl("/admin/productos#crear-categoria"));
  verify(repo).actualizarCategoria(8L,"Calzado nuevo","Prueba");
 }
 @Test @WithMockUser(roles="ADMINISTRADOR") void eliminarCategoria() throws Exception {
  mvc.perform(post("/admin/categorias/8/eliminar").with(csrf())).andExpect(status().is3xxRedirection());
  verify(repo).eliminarCategoria(8L);
 }
 @Test @WithMockUser(roles="ADMINISTRADOR") void actualizarVariante() throws Exception {
  mvc.perform(post("/admin/variantes/11/actualizar").with(csrf()).param("talla","L").param("color","Azul").param("precio","50000.00").param("minimo","4"))
   .andExpect(status().is3xxRedirection());
  verify(repo).actualizarVariante(11L,"L","Azul",new BigDecimal("50000.00"),4);
 }
 @Test @WithMockUser(roles="ADMINISTRADOR") void eliminarVariante() throws Exception {
  mvc.perform(post("/admin/variantes/11/eliminar").with(csrf())).andExpect(status().is3xxRedirection());
  verify(repo).eliminarVariante(11L);
 }
 @Test @WithMockUser(roles="CLIENTE") void clienteNoEliminaVariantes() throws Exception {
  mvc.perform(post("/admin/variantes/11/eliminar").with(csrf())).andExpect(status().isForbidden());
  verify(repo,never()).eliminarVariante(anyLong());
 }
 @Test @WithMockUser(username="ana@hidefit.test",roles="CLIENTE") void carritoEnUnaLlamadaAtomica() throws Exception {
  when(repo.idUsuario("ana@hidefit.test")).thenReturn(7L);
  mvc.perform(post("/cliente/carrito/agregar").with(csrf()).param("variante","11").param("cantidad","2"))
   .andExpect(status().is3xxRedirection()).andExpect(redirectedUrl("/cliente/carrito?agregado"));
  verify(repo).agregarCarritoAtomico(7L,11L,2);
  verify(repo,never()).crearVenta(anyLong(),nullable(Long.class),nullable(String.class));
 }
 @Test @WithMockUser(roles="ADMINISTRADOR") void productosMuestraCrudCompleto() throws Exception {
  when(repo.categorias()).thenReturn(List.of(Map.of("ID_CATEGORIA",8,"NOMBRE_CATEGORIA","Calzado","DESCRIPCION","Deporte")));
  when(repo.variantesAdministracion()).thenReturn(List.of(Map.of("ID_VARIANTE",11,"SKU","CAL-001","NOMBRE","Zapato","TALLA","40","COLOR","Azul","PRECIO",50000,"STOCK_ACTUAL",0,"STOCK_MINIMO",4,"ESTADO","INACTIVO")));
  mvc.perform(get("/admin/productos")).andExpect(status().isOk()).andExpect(content().string(containsString("/admin/categorias/8/actualizar")))
   .andExpect(content().string(containsString("/admin/variantes/11/eliminar"))).andExpect(content().string(containsString("INACTIVO")));
 }
 @Test @WithMockUser(roles="ADMINISTRADOR") void actualizarProductoConIdDelFormulario() throws Exception {
  mvc.perform(post("/admin/productos/actualizar").with(csrf()).param("id","19").param("nombre","Camiseta").param("categoria","8").param("marca","Fit").param("precio","45000").param("descripcion","Prueba"))
   .andExpect(status().is3xxRedirection());
  verify(repo).actualizarProducto(19L,"Camiseta",8L,"Fit",new BigDecimal("45000"),"Prueba");
 }
 @Test @WithMockUser(roles="ADMINISTRADOR") void eliminarProveedorConIdDelFormulario() throws Exception {
  mvc.perform(post("/admin/proveedores/eliminar").with(csrf()).param("id","23")).andExpect(status().is3xxRedirection());
  verify(repo).eliminarProveedor(23L);
 }
}
