package uni.isw.siclo.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ProveedorRequest {

    @NotBlank(message = "El RUC es obligatorio")
    @Pattern(regexp = "\\d{11}", message = "El RUC debe tener 11 dígitos")
    private String ruc;

    @NotBlank(message = "La razón social es obligatoria")
    @Size(max = 100, message = "La razón social admite hasta 100 caracteres")
    private String razonSocial;

    @Size(max = 100, message = "El contacto admite hasta 100 caracteres")
    private String contacto;

    @Size(max = 20, message = "El teléfono admite hasta 20 caracteres")
    private String telefono;

    @NotBlank(message = "El correo es obligatorio")
    @Email(message = "El correo no es válido")
    @Size(max = 120, message = "El correo admite hasta 120 caracteres")
    private String correo;

    @Size(max = 255, message = "La dirección admite hasta 255 caracteres")
    private String direccion;
}
