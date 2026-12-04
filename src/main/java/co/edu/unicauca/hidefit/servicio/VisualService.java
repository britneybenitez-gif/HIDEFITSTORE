package co.edu.unicauca.hidefit.servicio;

import java.math.BigDecimal;
import java.text.Normalizer;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import org.springframework.stereotype.Service;

/** Formato y agregaciones de presentación; las reglas de negocio permanecen en Oracle. */
@Service
public class VisualService {
 public String imagen(Object nombre) {
  String n=Normalizer.normalize(String.valueOf(nombre),Normalizer.Form.NFD).replaceAll("\\p{M}","").toLowerCase(Locale.ROOT);
  for(String key:List.of("camiseta","jogger","hoodie","top","botella")) if(n.contains(key)) return "/img/"+key+".webp";
  if(n.contains("zapatilla")||n.contains("calzado")) return "/img/calzado.webp";
  return "/img/producto.svg";
 }
 public BigDecimal suma(List<Map<String,Object>> filas,String campo){
  return filas.stream().map(f->numero(f.get(campo))).reduce(BigDecimal.ZERO,BigDecimal::add);
 }
 public BigDecimal sumaPagadas(List<Map<String,Object>> filas,String campo){
  return suma(filas.stream().filter(f->List.of("PAGADO","ENVIADO","ENTREGADO").contains(String.valueOf(f.get("ESTADO")))).toList(),campo);
 }
 public BigDecimal pendientes(List<Map<String,Object>> filas){return suma(filas.stream().filter(f->"PENDIENTE_PAGO".equals(f.get("ESTADO"))).toList(),"TOTAL");}
 public long stockBajo(List<Map<String,Object>> filas){return filas.stream().filter(f->numero(f.get("STOCK_ACTUAL")).compareTo(numero(f.get("STOCK_MINIMO")))<=0).count();}
 public int porcentaje(Object valor,Object total){BigDecimal t=numero(total);return t.signum()==0?0:numero(valor).multiply(BigDecimal.valueOf(100)).divide(t,0,java.math.RoundingMode.HALF_UP).intValue();}
 public String dinero(Object valor){return "$"+java.text.NumberFormat.getIntegerInstance(Locale.forLanguageTag("es-CO")).format(numero(valor))+" COP";}
 private BigDecimal numero(Object n){return n==null?BigDecimal.ZERO:new BigDecimal(n.toString());}
}
