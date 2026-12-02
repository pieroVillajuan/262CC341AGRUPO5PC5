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
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import uni.isw.siclo.dto.ProveedorRequest;
import uni.isw.siclo.dto.ProveedorResponse;
import uni.isw.siclo.service.ProveedorService;

@RestController
@RequestMapping("/api/proveedores")
public class ProveedorController {

    private final ProveedorService servicio;

    @Autowired
    public ProveedorController(ProveedorService servicio) {
        this.servicio = servicio;
    }
    @GetMapping
    public List<ProveedorResponse> buscar(@RequestParam(name = "q", defaultValue = "") String q) {
        return servicio.buscar(q);
    }
    @GetMapping("/{id}")
    public ProveedorResponse obtener(@PathVariable Long id) {
        return servicio.obtener(id);
    }
    @PostMapping
    public ResponseEntity<ProveedorResponse> registrar(@Valid @RequestBody ProveedorRequest request) {
        ProveedorResponse creado = servicio.registrar(request);
        return ResponseEntity.created(URI.create("/api/proveedores/" + creado.getId())).body(creado);
    }
}
