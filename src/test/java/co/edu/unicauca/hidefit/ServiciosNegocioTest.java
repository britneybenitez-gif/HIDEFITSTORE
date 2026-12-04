package co.edu.unicauca.hidefit;

import co.edu.unicauca.hidefit.repositorio.HideFitRepository;
import co.edu.unicauca.hidefit.servicio.ClienteService;
import co.edu.unicauca.hidefit.servicio.ReporteService;
import co.edu.unicauca.hidefit.servicio.VentaService;
import java.math.BigDecimal;
import java.util.List;
import java.util.Map;
import org.junit.jupiter.api.Test;
import org.springframework.security.access.AccessDeniedException;
import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

class ServiciosNegocioTest {
    private final HideFitRepository repo = mock(HideFitRepository.class);

    @Test void carritoSinVentaNoConsultaStockNiDetalle() {
        when(repo.idUsuario("cliente@test.co")).thenReturn(7L);
        when(repo.carritoActivo(7L)).thenReturn(List.of());
        var vista = new ClienteService(repo).consultarCarrito("cliente@test.co");
        assertNull(vista.carrito());
        assertTrue(vista.detalles().isEmpty());
        assertFalse(vista.stockValido());
        verify(repo, never()).validarStockVenta(anyLong());
        verify(repo, never()).detallesCarrito(anyLong(), anyLong());
    }

    @Test void pagoAjenoNoConsultaDatosPrivados() {
        when(repo.idUsuario("cliente@test.co")).thenReturn(7L);
        when(repo.ventasCliente(7L)).thenReturn(List.of(Map.of("ID_VENTA", 21L)));
        var service = new ClienteService(repo);
        assertThrows(AccessDeniedException.class, () -> service.consultarPago("cliente@test.co", 99L));
        verify(repo, never()).pagosPedido(anyLong(), anyLong());
        verify(repo, never()).detallesCarrito(anyLong(), anyLong());
    }

    @Test void reporteNormalizaPeriodoNoPermitidoYUsaClienteAutenticado() {
        when(repo.idUsuario("cliente@test.co")).thenReturn(7L);
        when(repo.totalComprasCliente(7L)).thenReturn(BigDecimal.TEN);
        var vista = new ReporteService(repo).consultarReportes("cliente@test.co", 123);
        assertEquals(0, vista.dias());
        assertEquals(BigDecimal.TEN, vista.totalHistorico());
        verify(repo).reporteCategorias(7L, 0);
        verify(repo).reporteProductos(7L, 0);
        verify(repo).reporteMeses(7L, 0);
    }

    @Test void vendedorVerificaAutorizacionAntesDeAgregarDetalle() {
        when(repo.idUsuario("vendedor@test.co")).thenReturn(3L);
        new VentaService(repo).agregarDetalleVendedor(40L,"vendedor@test.co",11L,2);
        var orden = inOrder(repo);
        orden.verify(repo).idUsuario("vendedor@test.co");
        orden.verify(repo).verificarVendedor(40L,3L);
        orden.verify(repo).detalleVenta(40L,11L,2);
    }
}
