package co.edu.unicauca.hidefit.excepcion;

import org.springframework.security.access.AccessDeniedException;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.ControllerAdvice;
import org.springframework.web.bind.annotation.ExceptionHandler;

@ControllerAdvice(basePackages="co.edu.unicauca.hidefit.controlador")
public class GlobalExceptionHandler {
 @ExceptionHandler({Exception.class})
 public String error(Exception e,Model model){
  // Mostrar solo errores de negocio ORA-20xxx, nunca consultas ni la traza interna.
  String mensaje = "No se pudo completar la operacion. Verifica los datos y las reglas de negocio.";
  if(e instanceof AccessDeniedException) mensaje = "Operacion no autorizada";
  else {
   Throwable causa = e;
   while(causa != null){
    String detalle=causa.getMessage();
    if(detalle != null){
     java.util.regex.Matcher m=java.util.regex.Pattern
       .compile("ORA-20[0-9]{3}: ([^\\r\\n]+)").matcher(detalle);
     if(m.find()){mensaje=m.group(1);break;}
    }
    causa=causa.getCause();
   }
  }
  model.addAttribute("mensaje",mensaje);
  return "error";
 }
}
