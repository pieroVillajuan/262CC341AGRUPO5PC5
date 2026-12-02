package uni.isw.siclo.dto;

import java.time.LocalDate;
import java.util.List;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class SolicitudCotizacionResponse {

    private Long id;
    private String nro;
    private LocalDate fecha;
    private LocalDate fechaLimite;
    private String estado;
    private String jefeLogistica;
    private List<SolicitudItemResponse> items;
    private List<ProveedorResponse> proveedores;
}
