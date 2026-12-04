package co.edu.unicauca.hidefit.dto;

import java.util.List;
import java.util.Map;

/** Datos del pedido y pagos autorizados para la vista. Conserva los nombres de columnas de Oracle. */
public record PagoVista(Map<String,Object> pedido, List<Map<String,Object>> detalles, List<Map<String,Object>> pagos, boolean solicitudPendiente) { }
