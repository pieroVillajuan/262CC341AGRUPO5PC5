package uni.isw.siclo.dto;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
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
public class SolicitudCotizacionRequest {

    @NotNull(message = "La fecha es obligatoria")
    private LocalDate fecha;

    @NotNull(message = "La fecha límite es obligatoria")
    private LocalDate fechaLimite;

        private Long idJefeLogistica;

    @NotEmpty(message = "Debe indicar al menos un ítem")
    @Valid
    private List<SolicitudItemRequest> items;

    @NotEmpty(message = "Debe elegir al menos un proveedor")
    private List<Long> idsProveedores;
}
