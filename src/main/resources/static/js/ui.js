import { iniciarNavegacion } from './modulos/navegacion.js';
import { iniciarAutenticacion } from './modulos/autenticacion.js';
import { iniciarCatalogo } from './modulos/catalogo.js';
import { iniciarTablas } from './modulos/tablas.js';
import { iniciarProductos } from './modulos/productos.js';
import { iniciarFormularios } from './modulos/formularios.js';

// Único punto de entrada de la interfaz. Los módulos no acceden a Oracle.
document.addEventListener('DOMContentLoaded', () => {
 iniciarNavegacion();
 iniciarAutenticacion();
 iniciarCatalogo();
 iniciarTablas();
 iniciarProductos();
 iniciarFormularios();
});
