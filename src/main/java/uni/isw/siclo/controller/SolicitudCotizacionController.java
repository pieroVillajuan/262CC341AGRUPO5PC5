package uni.isw.siclo.controller;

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
public class SolicitudCotizacionController {

    private final SolicitudCotizacionService servicio;

    @Autowired
    public SolicitudCotizacionController(SolicitudCotizacionService servicio) {
        this.servicio = servicio;
    }
    @PostMapping
    public ResponseEntity<SolicitudCotizacionResponse> crear(@Valid @RequestBody SolicitudCotizacionRequest request) {
        SolicitudCotizacionResponse creada = servicio.crear(request);
        return ResponseEntity.created(URI.create("/api/solicitudes-cotizacion/" + creada.getId())).body(creada);
    }
    @GetMapping
    public List<SolicitudCotizacionResponse> listar() {
        return servicio.listar();
    }
    @GetMapping("/{id}")
    public SolicitudCotizacionResponse obtener(@PathVariable Long id) {
        return servicio.obtener(id);
    }
}
