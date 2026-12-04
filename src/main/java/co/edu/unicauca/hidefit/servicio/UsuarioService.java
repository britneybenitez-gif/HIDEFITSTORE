package co.edu.unicauca.hidefit.servicio;

import co.edu.unicauca.hidefit.repositorio.HideFitRepository;
import java.util.*;
import org.springframework.stereotype.Service;

/** Coordina operaciones del módulo Usuario; las reglas SQL permanecen en Oracle. */
@Service
public class UsuarioService {
 private final HideFitRepository repo;
 public UsuarioService(HideFitRepository repo) { this.repo=repo; }

 public void desactivarUsuario(long id) {
  repo.desactivarUsuario(id);
 }

 public long registrarCliente(String nombre,String apellido,String telefono,String direccion,String correo,String contrasena) {
  return repo.registrarCliente(nombre, apellido, telefono, direccion, correo, contrasena);
 }

 public List<Map<String,Object>> usuarios() {
  return repo.usuarios();
 }
}
