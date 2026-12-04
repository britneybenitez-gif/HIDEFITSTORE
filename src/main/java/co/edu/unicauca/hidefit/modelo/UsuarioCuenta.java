package co.edu.unicauca.hidefit.modelo;
/** Datos de la cuenta recuperados mediante PKG_APP_SEGURIDAD, sin ORM. */
public record UsuarioCuenta(String correo, String passwordHash, String estado, String rol) {}
