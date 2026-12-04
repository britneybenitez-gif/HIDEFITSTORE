package co.edu.unicauca.hidefit;
import co.edu.unicauca.hidefit.servicio.VisualService;
import java.math.BigDecimal;
import java.util.List;
import java.util.Map;
import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;
class VisualServiceTest {
 private final VisualService service=new VisualService();
 @Test void calculaMetricasSinDatosFicticios(){
  List<Map<String,Object>> rows=List.of(Map.of("ESTADO","PAGADO","VALOR",100),Map.of("ESTADO","EN_CARRITO","VALOR",500));
  assertEquals(new BigDecimal("600"),service.suma(rows,"VALOR"));
  assertEquals(new BigDecimal("100"),service.sumaPagadas(rows,"VALOR"));
  assertEquals(25,service.porcentaje(1,4));
  assertEquals(0,service.porcentaje(0,0));
 }
 @Test void identificaStockMinimo(){assertEquals(1,service.stockBajo(List.of(Map.of("STOCK_ACTUAL",5,"STOCK_MINIMO",5),Map.of("STOCK_ACTUAL",8,"STOCK_MINIMO",5))));}
 @Test void imagenPorNombre(){assertEquals("/img/calzado.webp",service.imagen("Zapatillas training"));assertEquals("/img/producto.svg",service.imagen("Guantes"));}
}
