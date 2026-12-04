package co.edu.unicauca.hidefit.dto;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

/** Resultado de las consultas de reportes del cliente. Conserva los nombres de columnas de Oracle. */
public record ReportesClienteVista(int dias, BigDecimal totalHistorico, List<Map<String,Object>> categorias, List<Map<String,Object>> productos, List<Map<String,Object>> meses) { }
