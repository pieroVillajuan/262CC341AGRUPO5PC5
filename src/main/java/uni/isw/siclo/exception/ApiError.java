package uni.isw.siclo.exception;

import java.time.LocalDateTime;
import java.util.List;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ApiError {

    private LocalDateTime fecha;
    private int status;
    private String error;
    private String mensaje;
    private List<String> detalles;
    private String ruta;
}
