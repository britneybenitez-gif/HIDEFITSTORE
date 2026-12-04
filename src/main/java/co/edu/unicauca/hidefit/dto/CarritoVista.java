package co.edu.unicauca.hidefit.dto;

import java.util.List;
import java.util.Map;

/** Datos de un carrito y sus líneas para la vista. Conserva los nombres de columnas de Oracle. */
public record CarritoVista(Map<String,Object> carrito, List<Map<String,Object>> detalles, boolean stockValido) { }
