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
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import uni.isw.siclo.dto.ProveedorRequest;
import uni.isw.siclo.dto.ProveedorResponse;
import uni.isw.siclo.service.ProveedorService;

@RestController
@RequestMapping("/api/proveedores")
@Tag(name = "Proveedores", description = "CUS 8.0 Registrar Proveedor y CUS 1.1 Buscar Proveedor")
public class ProveedorController {

    private final ProveedorService servicio;

    @Autowired
    public ProveedorController(ProveedorService servicio) {
        this.servicio = servicio;
    }

    @Operation(summary = "Buscar proveedores por RUC o razón social (CUS 1.1)")
    @ApiResponse(responseCode = "200", description = "Lista de coincidencias (puede venir vacía)")
    @GetMapping
    public List<ProveedorResponse> buscar(@RequestParam(name = "q", defaultValue = "") String q) {
        return servicio.buscar(q);
    }

    @Operation(summary = "Obtener un proveedor por su id")
    @ApiResponse(responseCode = "200", description = "Proveedor encontrado")
    @ApiResponse(responseCode = "404", description = "No existe ese id")
    @GetMapping("/{id}")
    public ProveedorResponse obtener(@PathVariable Long id) {
        return servicio.obtener(id);
    }

    @Operation(summary = "Registrar un proveedor nuevo (CUS 8.0)")
    @ApiResponse(responseCode = "201", description = "Proveedor creado")
    @ApiResponse(responseCode = "400", description = "Datos inválidos (RUC sin 11 dígitos, correo mal escrito...)")
    @ApiResponse(responseCode = "409", description = "Ya existe un proveedor con ese RUC")
    @PostMapping
    public ResponseEntity<ProveedorResponse> registrar(@Valid @RequestBody ProveedorRequest request) {
        ProveedorResponse creado = servicio.registrar(request);
        return ResponseEntity.created(URI.create("/api/proveedores/" + creado.getId())).body(creado);
    }
}
