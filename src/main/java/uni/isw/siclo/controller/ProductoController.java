package uni.isw.siclo.controller;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import uni.isw.siclo.dto.ProductoResponse;
import uni.isw.siclo.service.SolicitudCotizacionService;

@RestController
@RequestMapping("/api/productos")
public class ProductoController {

    private final SolicitudCotizacionService servicio;

    @Autowired
    public ProductoController(SolicitudCotizacionService servicio) {
        this.servicio = servicio;
    }
    @GetMapping
    public List<ProductoResponse> listar() {
        return servicio.listarProductos();
    }
}
