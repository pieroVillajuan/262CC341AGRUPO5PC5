package uni.isw.siclo.controller;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import uni.isw.siclo.dto.ProductoResponse;
import uni.isw.siclo.service.SolicitudCotizacionService;

@RestController
@RequestMapping("/api/productos")
@Tag(name = "Productos", description = "Catálogo de productos para armar el detalle de la solicitud")
public class ProductoController {

    private final SolicitudCotizacionService servicio;

    @Autowired
    public ProductoController(SolicitudCotizacionService servicio) {
        this.servicio = servicio;
    }

    @Operation(summary = "Listar el catálogo de productos")
    @GetMapping
    public List<ProductoResponse> listar() {
        return servicio.listarProductos();
    }
}
