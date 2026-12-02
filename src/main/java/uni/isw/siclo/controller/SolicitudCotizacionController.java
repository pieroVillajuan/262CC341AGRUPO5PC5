package uni.isw.siclo.controller;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.responses.ApiResponse;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import java.net.URI;
import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import uni.isw.siclo.dto.SolicitudCotizacionRequest;
import uni.isw.siclo.dto.SolicitudCotizacionResponse;
import uni.isw.siclo.service.SolicitudCotizacionService;

@RestController
@RequestMapping("/api/solicitudes-cotizacion")
@Tag(name = "Solicitudes de cotización", description = "CUS 1.0 Solicitar Cotización")
public class SolicitudCotizacionController {

    private final SolicitudCotizacionService servicio;

    @Autowired
    public SolicitudCotizacionController(SolicitudCotizacionService servicio) {
        this.servicio = servicio;
    }

    @Operation(summary = "Emitir una solicitud de cotización a uno o más proveedores (CUS 1.0)")
    @ApiResponse(responseCode = "201", description = "Solicitud emitida; devuelve el número SC-xxxxxx")
    @ApiResponse(responseCode = "400", description = "Datos inválidos o regla de negocio incumplida (fecha límite anterior a la fecha, producto repetido...)")
    @ApiResponse(responseCode = "404", description = "Producto, proveedor o jefe de logística inexistente")
    @PostMapping
    public ResponseEntity<SolicitudCotizacionResponse> crear(@Valid @RequestBody SolicitudCotizacionRequest request) {
        SolicitudCotizacionResponse creada = servicio.crear(request);
        return ResponseEntity.created(URI.create("/api/solicitudes-cotizacion/" + creada.getId())).body(creada);
    }

    @Operation(summary = "Listar las solicitudes emitidas (la más reciente primero)")
    @GetMapping
    public List<SolicitudCotizacionResponse> listar() {
        return servicio.listar();
    }

    @Operation(summary = "Obtener una solicitud con sus ítems y proveedores")
    @ApiResponse(responseCode = "404", description = "No existe esa solicitud")
    @GetMapping("/{id}")
    public SolicitudCotizacionResponse obtener(@PathVariable Long id) {
        return servicio.obtener(id);
    }
}
